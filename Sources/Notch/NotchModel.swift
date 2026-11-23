import AppKit
import Combine
import SwiftUI

@MainActor
final class NotchModel: ObservableObject {
    enum State { case closed, open }
    enum Tab: String, CaseIterable {
        case home, shelf, office
        var symbol: String { ["house.fill", "tray.full.fill", "building.2.fill"][Self.allCases.firstIndex(of: self)!] }
        var label: String { rawValue.capitalized }
    }

    @Published var state: State = .closed
    /// Saved as `lastTab` on every change, so Last used survives a relaunch (OFF-25).
    @Published var tab: Tab = .home { didSet { saveLast() } }
    /// Shelf tab: Files or Clipboard (OFF-24).
    enum ShelfMode { case files, clipboard }
    @Published var shelfMode: ShelfMode = .files { didSet { saveLast() } }
    /// Size of the physical notch (or a fallback pill on Macs without one).
    @Published private(set) var notchSize = CGSize(width: 185, height: 32)
    @Published private(set) var hasNotch = true
    @Published private(set) var chargingFlash = false

    let openSize = CGSize(width: 600, height: 190)

    let player = NowPlaying()
    let battery = BatteryMonitor()
    let shelf = Shelf()
    let clipboard = ClipboardHistory()
    let audio = AudioTap()
    let office = OfficeMonitor()
    let weather = WeatherModel.shared

    /// Set by NotchWindowController: is the pointer really over the open panel (with a few points of slop)?
    var pointerInsideOpenPanel: () -> Bool = { false }

    private var hovering = false
    private var dropTargeted = false
    private var pending: Task<Void, Never>?
    private var flashTask: Task<Void, Never>?
    private var playingSub: AnyCancellable?

    init() {
        // Read before anything can write it (observers don't run inside init).
        let defaults = UserDefaults.standard
        (tab, shelfMode) = OpenTab.restore(saved: defaults.string(forKey: OpenTab.lastKey),
                                           clipboardOn: defaults.object(forKey: ClipboardHistory.defaultsKey) as? Bool ?? true)
        battery.onPlugIn = { [weak self] in self?.flashCharging() }
        // Capture the playing app's audio for the equalizer only while it plays; re-tap if the source changes.
        playingSub = player.$isPlaying.combineLatest(player.$source)
            .map { $0 ? $1?.bundleID : nil }
            .removeDuplicates()
            .sink { [audio] in audio.follow($0) }
    }

    func configure(for screen: NSScreen) {
        if let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            hasNotch = true
            notchSize = CGSize(width: screen.frame.width - left.width - right.width,
                               height: screen.safeAreaInsets.top)
        } else {
            hasNotch = false
            let menuBar = screen.frame.maxY - screen.visibleFrame.maxY
            notchSize = CGSize(width: 190, height: max(menuBar, 24))
        }
    }

    func setHovering(_ value: Bool) { guard value != hovering else { return }; hovering = value; reevaluate() }

    func setDropTargeted(_ value: Bool) {
        dropTargeted = value
        if value { tab = .shelf; shelfMode = .files }
        reevaluate()
    }

    private func saveLast() {
        let value = OpenTab.saved(tab, shelfMode)
        if UserDefaults.standard.string(forKey: OpenTab.lastKey) != value { UserDefaults.standard.set(value, forKey: OpenTab.lastKey) }
    }

    /// The "Open to" setting, applied as the panel opens (not after a drag, which keeps Shelf · Files).
    private func applyOpenTab() {
        let d = UserDefaults.standard
        guard let place = OpenTab.apply(d.string(forKey: OpenTab.settingKey), clipboardOn: d.bool(forKey: ClipboardHistory.defaultsKey)) else { return }
        if tab != place.tab { tab = place.tab }
        if let mode = place.mode, shelfMode != mode { shelfMode = mode }
    }

    private func reevaluate() {
        pending?.cancel()
        let wantsOpen = hovering || dropTargeted
        let delay: Duration = wantsOpen ? .zero : .milliseconds(80)
        pending = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled, let self else { return }
            if wantsOpen, self.state == .closed {
                if !self.dropTargeted { self.applyOpenTab() }   // same step as opening: no flash of the old tab
                self.state = .open
                NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
            } else if !wantsOpen {
                // SwiftUI reports hover "ended" whenever the content's view tree changes (removing a shelf
                // item, Clear), with the pointer still inside. Only close once the pointer has really left;
                // polling here, not waiting for another hover event, means it can never stick open.
                while self.state == .open, self.pointerInsideOpenPanel() {
                    try? await Task.sleep(for: .milliseconds(80))
                    if Task.isCancelled { return }
                }
                self.state = .closed
            }
        }
    }

    private func flashCharging() {
        flashTask?.cancel()
        chargingFlash = true
        flashTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            self?.chargingFlash = false
        }
    }
}
