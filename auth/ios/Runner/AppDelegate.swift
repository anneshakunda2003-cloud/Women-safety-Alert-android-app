import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    GMSServices.provideAPIKey("AIzaSyD8ScihCwnOL5jVa8-7wZ6SDvOcRx0kmcU")

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

