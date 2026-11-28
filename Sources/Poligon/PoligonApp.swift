import AppKit
import SwiftUI
import WheelKit

/// Полигон — игра для руля: джипы, холмы, трамплины, моды и отдача.
/// Руль подключается через WheelKit из Баранки (github.com/garik-sukhanov/baranka).
@main
struct PoligonApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // Своё окно игра открывает сама (DriveLauncher); здесь только меню приложения.
        Settings { EmptyView() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var wheel: WheelController!
    private let drive = DriveLauncher()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        Migration.fromBaranka()
        wheel = WheelController()
        drive.onClosed = { NSApp.terminate(nil) }
        if !SelfTest.runIfRequested(wheel: wheel, drive: drive) {
            drive.open(wheel: wheel)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !drive.isOpen { drive.open(wheel: wheel) }
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        wheel?.endGame()
    }
}

/// Полигон раньше жил внутри Баранки: один раз забрать оттуда раскладку кнопок, машину и моды.
enum Migration {
    static func fromBaranka() {
        let mine = UserDefaults.standard
        guard !mine.bool(forKey: "migratedFromBaranka"),
              let old = UserDefaults(suiteName: "me.garik.Baranka") else { return }
        for key in ["bindings", "music", "modTurbo", "modWings", "modWeapons", "vehicle"]
        where mine.object(forKey: key) == nil {
            if let v = old.object(forKey: key) { mine.set(v, forKey: key) }
        }
        mine.set(true, forKey: "migratedFromBaranka")
    }
}

/// Ключи запуска: --window (в окне, не на весь экран) или --selftest (автопилот + журнал в stdout, выход через 16 с).
/// Старые имена --drive и --drive-selftest тоже работают.
@MainActor
enum SelfTest {
    static func runIfRequested(wheel: WheelController, drive: DriveLauncher) -> Bool {
        let args = CommandLine.arguments
        if args.contains("--window") || args.contains("--drive") {
            drive.open(wheel: wheel, fullScreen: false)
            if ProcessInfo.processInfo.environment["BARANKA_MENU"] != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { drive.toggleMenuForTest() }
            }
            return true
        } else if args.contains("--selftest") || args.contains("--drive-selftest") {
            let straight = ProcessInfo.processInfo.environment["BARANKA_STRAIGHT"] != nil
            let turn = ProcessInfo.processInfo.environment["BARANKA_TURN"] != nil
            let jump = ProcessInfo.processInfo.environment["BARANKA_JUMP"] != nil
            let fly = ProcessInfo.processInfo.environment["BARANKA_FLY"] != nil
            let far = ProcessInfo.processInfo.environment["BARANKA_FAR"] != nil
            let idle = ProcessInfo.processInfo.environment["BARANKA_IDLE"] != nil
            drive.open(wheel: wheel, fullScreen: false, autopilot: { t in
                if straight { return t < 1.5 ? (0, 0, 0) : (1, 0, 0) } // газ в пол до края карты
                if jump { return t < 1.0 ? (0, 0, 0) : t < 9 ? (1, 0, 0) : (0, 0.5, 0) } // разгон на трамплин и приземление
                if idle { return (0, 0, 0) }
                if far { return t < 1.0 ? (0, 0, 0) : t < 7 ? (1, 0, 0) : (1, 0.12, 0) } // долгий полёт по прямой
                if fly { return t < 1.0 ? (0, 0, 0) : t < 7 ? (1, 0, 0) : t < 10 ? (1, 0.8, 0) : (1, 0, t < 14 ? 0.6 : 0) } // взлёт, набор, вираж
                if turn { return t < 1.5 ? (0, 0, 0) : t < 6 ? (1, 0, 0) : (1, 0, t < 11 ? 1 : -1) } // руль в упор на скорости
                switch t {
                case ..<1.5: return (0, 0, 0)          // машина садится на подвеску
                case ..<8: return (0.8, 0, 0)          // прямо — в стенку из ящиков
                case ..<10: return (0, 1, 0)           // тормоз
                case ..<13: return (0.7, 0, 0.6)       // газ и руль вправо
                default: return (0.7, 0, -0.6)         // руль влево
                }
            }, log: { print($0); fflush(stdout) })
            // BARANKA_SNAP=путь@секунды[,путь@секунды…] — снимки сцены.
            for item in (ProcessInfo.processInfo.environment["BARANKA_SNAP"] ?? "").split(separator: ",") {
                let parts = item.split(separator: "@")
                guard parts.count == 2, let t = Double(parts[1]) else { continue }
                DispatchQueue.main.asyncAfter(deadline: .now() + t) { drive.snapshotForTest(to: String(parts[0])) }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + (straight || far ? 32 : 16)) { exit(0) }
            return true
        }
        return false
    }
}
