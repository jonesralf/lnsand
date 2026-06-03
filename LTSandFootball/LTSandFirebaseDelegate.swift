import FirebaseAnalytics
import FirebaseCore
import FirebaseMessaging
import UIKit
import UserNotifications

final class LTSandFirebaseDelegate: NSObject, UIApplicationDelegate, @preconcurrency UNUserNotificationCenterDelegate, @preconcurrency MessagingDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        Analytics.setAnalyticsCollectionEnabled(true)
        Analytics.logEvent(AnalyticsEventAppOpen, parameters: [
            AnalyticsParameterMethod: "lt_sand_launch"
        ])

        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
        requestPushAuthorization(for: application)

        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        UserDefaults.standard.set(error.localizedDescription, forKey: "lt_sand_push_registration_error")
    }

    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        UserDefaults.standard.set(fcmToken, forKey: "lt_sand_fcm_token")
        NotificationCenter.default.post(
            name: .ltSandFCMTokenDidRefresh,
            object: nil,
            userInfo: ["token": fcmToken ?? ""]
        )
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        Analytics.logEvent("push_foreground_received", parameters: [
            "campaign": notification.request.content.threadIdentifier
        ])
        return [.banner, .sound, .badge, .list]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        Analytics.logEvent("push_opened", parameters: [
            "action": response.actionIdentifier,
            "campaign": response.notification.request.content.threadIdentifier
        ])
    }

    private func requestPushAuthorization(for application: UIApplication) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { isGranted, error in
            UserDefaults.standard.set(isGranted, forKey: "lt_sand_push_authorized")
            if let error {
                UserDefaults.standard.set(error.localizedDescription, forKey: "lt_sand_push_authorization_error")
            }

            guard isGranted else { return }
            DispatchQueue.main.async {
                application.registerForRemoteNotifications()
            }
        }
    }
}

extension Notification.Name {
    static let ltSandFCMTokenDidRefresh = Notification.Name("ltSandFCMTokenDidRefresh")
}
