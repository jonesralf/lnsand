import AnalyticsKit
import SwiftUI
import UIKit

@main
struct LTSandFootballApp: App {
    @UIApplicationDelegateAdaptor(LTSandFirebaseDelegate.self) private var firebaseDelegate
    private let analyticsConfiguration = AnalyticsConfiguration(
        serverDomain: "wunderinstack.online",
        analyticsToken: "e0e1c8c2940ce0644a014c52e08279ae3dc46b9f818263345c11881c744876a0",
        bundleID: "com.ln.sandfootball"
    )

    init() {
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor(red: 0.98, green: 0.94, blue: 0.84, alpha: 1)
        tabAppearance.shadowColor = UIColor.black.withAlphaComponent(0.08)
        tabAppearance.stackedLayoutAppearance.selected.iconColor = UIColor(red: 0.04, green: 0.38, blue: 0.32, alpha: 1)
        tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(red: 0.04, green: 0.38, blue: 0.32, alpha: 1)]
        tabAppearance.stackedLayoutAppearance.normal.iconColor = UIColor(red: 0.19, green: 0.16, blue: 0.12, alpha: 1)
        tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(red: 0.19, green: 0.16, blue: 0.12, alpha: 1)]
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithTransparentBackground()
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }

    var body: some Scene {
        WindowGroup {
            AnalyticsRootFlow(
                configuration: analyticsConfiguration,
                requestReviewBeforeCheck: false
            ) {
                LTSandFootballContentView()
            }
        }
    }
}
