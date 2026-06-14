import AppKit
import SpriteKit

// A SwiftPM executable has no Xcode app shell, so we build the window and
// run loop by hand. This is the only "plumbing" file — game logic lives in
// the scene files.

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        let size = CGSize(width: 960, height: 540)

        window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.center()
        window.title = "Plane Game"

        let view = SKView(frame: NSRect(origin: .zero, size: size))
        view.autoresizingMask = [.width, .height]
        view.showsFPS = true        // dev affordance — remove for "release"
        view.showsNodeCount = true

        let scene = GameScene(size: size)
        scene.scaleMode = .aspectFill
        view.presentScene(scene)

        window.contentView = view
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)   // grab focus when launched from a terminal
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
