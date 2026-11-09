import UIKit
import UserNotifications

/// Avisos nativos (APNs). La web de Scorely ya gestiona equipos y tipos de aviso con Web Push; dentro de la app
/// se le da a esa misma web un Notification/PushManager/serviceWorker de la app (ver `NativePush.script`):
/// pedir permiso y «suscribirse» llama aquí, y la suscripción que la web guarda en /api/push/subscribe (con la
/// sesión del usuario) lleva el endpoint https://apns.scorely.tv/v1/<entorno>/<token>. El servidor la envía por APNs.
/// Tocar un aviso abre el partido (campo `url` del aviso) dentro de la app.
final class NativePush: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NativePush()
    static let stateChanged = Notification.Name("ScorelyPushStateChanged")

    #if DEBUG
    static let env = "sandbox"
    #else
    static let env = "production"
    #endif

    private(set) var token: String? = UserDefaults.standard.string(forKey: "apnsToken")
    private(set) var permission = "default"   // default · granted · denied (los valores de Notification.permission)
    private var waiters: [(String?) -> Void] = []
    /// Abre una URL de scorely.tv en la app (lo pone el AppDelegate)
    var open: ((URL) -> Void)?

    func start() {
        UNUserNotificationCenter.current().delegate = self
        refresh()
    }

    func refresh(_ done: (() -> Void)? = nil) {
        UNUserNotificationCenter.current().getNotificationSettings { s in
            DispatchQueue.main.async {
                switch s.authorizationStatus {
                case .authorized, .provisional, .ephemeral: self.permission = "granted"
                case .denied: self.permission = "denied"
                default: self.permission = "default"
                }
                if self.permission == "granted" { UIApplication.shared.registerForRemoteNotifications() }
                NotificationCenter.default.post(name: Self.stateChanged, object: nil)
                done?()
            }
        }
    }

    /// Pide permiso (solo la primera vez sale el diálogo del sistema) y devuelve el estado.
    func request(_ done: @escaping (String) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            self.refresh { done(self.permission) }
        }
    }

    /// Permiso + token de APNs (hasta 10 s). Devuelve el token o nil.
    func subscribe(_ done: @escaping (String?) -> Void) {
        request { perm in
            guard perm == "granted" else { return done(nil) }
            if let t = self.token { return done(t) }
            self.waiters.append(done)
            UIApplication.shared.registerForRemoteNotifications()
            DispatchQueue.main.asyncAfter(deadline: .now() + 10) { self.flush(self.token) }
        }
    }

    func didRegister(_ deviceToken: Data) {
        let hex = deviceToken.map { String(format: "%02x", $0) }.joined()
        token = hex
        UserDefaults.standard.set(hex, forKey: "apnsToken")
        NotificationCenter.default.post(name: Self.stateChanged, object: nil)
        flush(hex)
    }

    func didFail(_ error: Error) { flush(nil) }

    private func flush(_ t: String?) {
        let w = waiters; waiters = []
        w.forEach { $0(t) }
    }

    // Con la app abierta el aviso también se ve (banner + sonido)
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    // Tocar el aviso: al partido
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if let u = Self.url(from: response.notification.request.content.userInfo) { open?(u) }
        completionHandler()
    }

    static func url(from info: [AnyHashable: Any]) -> URL? {
        guard let s = info["url"] as? String, !s.isEmpty else { return nil }
        if s.hasPrefix("/") { return URL(string: "https://scorely.tv" + s) }
        return URL(string: s)
    }

    /// JS que se inyecta al principio de cada página de scorely.tv dentro de la app.
    func script() -> String {
        """
        (function(){var h=window.webkit&&window.webkit.messageHandlers&&window.webkit.messageHandlers.scorelyPush;if(!h)return;
        var perm='\(permission)',token=\(token.map { "'\($0)'" } ?? "null"),env='\(Self.env)',seq=0,cbs={};
        window.__scorelyPush=function(id,ok,v){var c=cbs[id];delete cbs[id];if(v&&v.perm)perm=v.perm;if(v&&v.token)token=v.token;if(!c)return;ok?c[0](v):c[1](new Error((v&&v.error)||'denied'));};
        window.__scorelyPushState=function(p,t){perm=p;if(t)token=t;};
        function ask(cmd){return new Promise(function(res,rej){var id=++seq;cbs[id]=[res,rej];h.postMessage({id:id,cmd:cmd});});}
        function N(){}Object.defineProperty(N,'permission',{get:function(){return perm;}});
        N.requestPermission=function(cb){return ask('permission').then(function(v){if(typeof cb==='function')cb(v.perm);return v.perm;});};
        window.Notification=N;window.PushManager=function(){};
        function sub(){if(!token)return null;var ep='https://apns.scorely.tv/v1/'+env+'/'+token;return{endpoint:ep,expirationTime:null,options:{userVisibleOnly:true},
        toJSON:function(){return{endpoint:ep,expirationTime:null,keys:{p256dh:'apns',auth:'apns'}};},getKey:function(){return null;},unsubscribe:function(){return Promise.resolve(true);}};}
        var pm={getSubscription:function(){return Promise.resolve(perm==='granted'?sub():null);},
        subscribe:function(){return ask('subscribe').then(function(){var s=sub();if(!s)throw new Error('denied');return s;});},
        permissionState:function(){return Promise.resolve(perm==='default'?'prompt':perm);}};
        var noop=function(){},reg={scope:location.origin+'/',pushManager:pm,active:{state:'activated'},installing:null,waiting:null,
        showNotification:function(){return Promise.resolve();},getNotifications:function(){return Promise.resolve([]);},update:function(){return Promise.resolve(reg);},
        unregister:function(){return Promise.resolve(true);},addEventListener:noop,removeEventListener:noop};
        var sw={register:function(){return Promise.resolve(reg);},getRegistration:function(){return Promise.resolve(reg);},getRegistrations:function(){return Promise.resolve([reg]);},
        ready:Promise.resolve(reg),controller:null,addEventListener:noop,removeEventListener:noop,startMessages:noop};
        try{Object.defineProperty(navigator,'serviceWorker',{value:sw,configurable:true});}catch(e){}
        window.ScorelyApp={platform:'ios',push:true};})();
        """
    }
}
