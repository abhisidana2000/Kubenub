import AppKit

// GUI apps don't inherit the shell PATH, so probe absolute paths.
let kubectl = ["/opt/homebrew/bin/kubectl", "/usr/local/bin/kubectl", "/usr/bin/kubectl"]
    .first { FileManager.default.isExecutableFile(atPath: $0) }

@discardableResult
func kube(_ args: String...) -> String? {
    guard let kubectl else { return nil }
    let p = Process(), out = Pipe()
    p.executableURL = URL(fileURLWithPath: kubectl)
    p.arguments = ["config"] + args
    p.standardOutput = out
    p.standardError = FileHandle.nullDevice
    guard (try? p.run()) != nil else { return nil }
    let data = out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    guard p.terminationStatus == 0 else { return nil }
    return String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
}

func contexts() -> [String] {
    (kube("get-contexts", "-o", "name") ?? "").split(separator: "\n").map(String.init)
}

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    func applicationDidFinishLaunching(_ note: Notification) {
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        refresh()
        // ponytail: polls kubectl every 5s to catch terminal switches; watch the kubeconfig file if that ever matters
        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in self?.refresh() }
    }

    func refresh() {
        item.button?.title = "⎈ " + (kube("current-context") ?? "?")
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let current = kube("current-context")
        let names = contexts()
        if names.isEmpty {
            menu.addItem(withTitle: kubectl == nil ? "kubectl not found" : "No contexts found", action: nil, keyEquivalent: "")
        }
        for name in names {
            let entry = menu.addItem(withTitle: name, action: #selector(pick), keyEquivalent: "")
            entry.target = self
            entry.state = name == current ? .on : .off
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    @objc func pick(_ sender: NSMenuItem) {
        kube("use-context", sender.title)
        refresh()
    }
}

// Switches context and back; refuses to run against the real kubeconfig.
if CommandLine.arguments.contains("--self-check") {
    precondition(ProcessInfo.processInfo.environment["KUBECONFIG"] != nil, "set KUBECONFIG to a scratch copy")
    let original = kube("current-context")!
    let other = contexts().first { $0 != original }!
    kube("use-context", other)
    precondition(kube("current-context") == other, "switch failed")
    kube("use-context", original)
    precondition(kube("current-context") == original, "switch back failed")
    print("ok: \(original) -> \(other) -> \(original)")
    exit(0)
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
