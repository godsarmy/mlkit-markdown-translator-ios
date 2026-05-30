import SwiftUI

#if canImport(UIKit)
  import UIKit
#endif

#if canImport(UIKit)
  final class AppDelegate: NSObject, UIApplicationDelegate {
    static var orientationLock: UIInterfaceOrientationMask = .portrait

    func application(
      _: UIApplication,
      supportedInterfaceOrientationsFor _: UIWindow?
    ) -> UIInterfaceOrientationMask {
      Self.orientationLock
    }
  }
#endif

@main
struct ExampleAppApp: App {
  #if canImport(UIKit)
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
  #endif

  var body: some Scene {
    WindowGroup {
      ContentView()
    }
  }
}
