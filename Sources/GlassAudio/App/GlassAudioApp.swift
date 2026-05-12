import AppKit
import GlassAudioCore
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}

@main
struct GlassAudioApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var store = GlassAudioStore()

    var body: some Scene {
        Settings {
            SettingsView(store: store)
        }

        MenuBarExtra("GlassAudio", systemImage: "slider.horizontal.3") {
            MenuBarPanel(store: store)
                .frame(width: 380)
                .task {
                    IntentRuntime.shared.register(store: store)
                    await store.start()
                }
        }
        .menuBarExtraStyle(.window)
    }
}
