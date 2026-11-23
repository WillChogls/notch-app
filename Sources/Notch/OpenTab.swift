import Foundation

/// Which tab the panel opens to (OFF-25, Resources/design/open-tab-plan.md). Setting key `openTab`.
enum OpenTab: String, CaseIterable {
    case last, home, files, clipboard, office

    static let settingKey = "openTab"
    /// The last tab, saved on every change so Last used survives a relaunch.
    static let lastKey = "lastTab"

    var label: String {
        switch self {
        case .last: "Last used"
        case .home: "Home"
        case .files: "Files"
        case .clipboard: "Clipboard"
        case .office: "Office"
        }
    }

    typealias Place = (tab: NotchModel.Tab, mode: NotchModel.ShelfMode)

    private var place: Place? {
        switch self {
        case .last: nil
        case .home: (.home, .files)
        case .files: (.shelf, .files)
        case .clipboard: (.shelf, .clipboard)
        case .office: (.office, .files)
        }
    }

    /// The fixed choice to apply on open, or nil for Last used (and unknown values). Clipboard with history off is Files.
    /// Home and Office leave the Shelf's own mode alone (`keepMode`).
    static func apply(_ raw: String?, clipboardOn: Bool) -> (tab: NotchModel.Tab, mode: NotchModel.ShelfMode?)? {
        guard let choice = raw.flatMap(OpenTab.init(rawValue:)), let p = choice.place else { return nil }
        if p.tab != .shelf { return (p.tab, nil) }
        return (.shelf, p.mode == .clipboard && !clipboardOn ? .files : p.mode)
    }

    /// The `lastTab` string for a tab and Shelf mode.
    static func saved(_ tab: NotchModel.Tab, _ mode: NotchModel.ShelfMode) -> String {
        switch tab {
        case .home: "home"
        case .office: "office"
        case .shelf: mode == .clipboard ? "clipboard" : "files"
        }
    }

    /// Launch: the saved place; clipboard with history off is Files; missing or unknown is Home.
    static func restore(saved: String?, clipboardOn: Bool) -> Place {
        guard let choice = saved.flatMap(OpenTab.init(rawValue:)), choice != .last, let p = choice.place else { return (.home, .files) }
        return p.mode == .clipboard && !clipboardOn ? (.shelf, .files) : p
    }
}

/// Runs with the self-checks (`NOTCH_SELFCHECK=1`).
enum OpenTabSelfCheck {
    static func run() {
        func a(_ raw: String?, _ on: Bool = true) -> String {
            guard let r = OpenTab.apply(raw, clipboardOn: on) else { return "nil" }
            return "\(r.tab)/\(r.mode.map { "\($0)" } ?? "keep")"
        }
        precondition(a("last") == "nil" && a(nil) == "nil" && a("junk") == "nil", "apply last/unknown")
        precondition(a("home") == "home/keep" && a("office") == "office/keep", "apply home/office")
        precondition(a("files") == "shelf/files" && a("clipboard") == "shelf/clipboard", "apply shelf")
        precondition(a("clipboard", false) == "shelf/files", "apply clipboard off")
        func r(_ s: String?, _ on: Bool = true) -> String { let p = OpenTab.restore(saved: s, clipboardOn: on); return "\(p.tab)/\(p.mode)" }
        precondition(r("home") == "home/files" && r("office") == "office/files", "restore home/office")
        precondition(r("files") == "shelf/files" && r("clipboard") == "shelf/clipboard", "restore shelf")
        precondition(r("clipboard", false) == "shelf/files", "restore clipboard off")
        precondition(r(nil) == "home/files" && r("junk") == "home/files" && r("last") == "home/files", "restore missing/junk")
        for (t, m) in [(NotchModel.Tab.home, NotchModel.ShelfMode.files), (.shelf, .files), (.shelf, .clipboard), (.office, .files)] {
            let back = OpenTab.restore(saved: OpenTab.saved(t, m), clipboardOn: true)
            precondition(back.tab == t && (t != .shelf || back.mode == m), "round trip \(t) \(m)")
        }
        print("open-tab self-check passed")
    }
}
