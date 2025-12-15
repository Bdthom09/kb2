//
//  kb2App.swift
//  kb2
//
//  Created by Bryant D. Thomas on 10/9/25.
//

import SwiftUI

@main
struct kb2App: App {
    class SceneDelegate: UIResponder, UIWindowSceneDelegate {
        func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
            // Ensure main view controller handles key commands
            if let windowScene = scene as? UIWindowScene {
                windowScene.keyWindow?.rootViewController?.viewDidLoad()
            }
        }
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
