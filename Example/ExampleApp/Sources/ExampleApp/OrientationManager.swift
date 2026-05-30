import SwiftUI

#if canImport(UIKit)
  import UIKit

  enum OrientationManager {
    static func lockToLandscape() {
      AppDelegate.orientationLock = .landscape
      rotate(to: .landscapeRight)
    }

    static func lockToPortrait() {
      AppDelegate.orientationLock = .portrait
      rotate(to: .portrait)
    }

    private static func rotate(to orientation: UIInterfaceOrientation) {
      if #available(iOS 16.0, *) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let targetScene =
          scenes.first { scene in
            scene.windows.contains(where: \.isKeyWindow)
          } ?? scenes.first

        targetScene?.requestGeometryUpdate(
          .iOS(interfaceOrientations: AppDelegate.orientationLock))
      }

      UIDevice.current.setValue(orientation.rawValue, forKey: "orientation")
      UINavigationController.attemptRotationToDeviceOrientation()
      UIViewController.attemptRotationToDeviceOrientation()
    }
  }
#else
  enum OrientationManager {
    static func lockToLandscape() {}
    static func lockToPortrait() {}
  }
#endif
