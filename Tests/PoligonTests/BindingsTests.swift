import XCTest
@testable import Poligon

final class BindingsTests: XCTestCase {
    func testWeaponPaddlesAreTriggersWhenArmed() {
        let b = Bindings.shared
        b.resetToDefaults()
        XCTAssertEqual(b.actions(for: [5], armed: false, gliding: false), [.gearForward])
        XCTAssertEqual(b.actions(for: [5], armed: true, gliding: false), [.rocket])
        XCTAssertEqual(b.actions(for: [12], armed: true, gliding: false), [.gun])
        XCTAssertEqual(b.actions(for: [11], armed: false, gliding: false), [])
    }

    func testShifterIsElevatorWhenGliding() {
        let b = Bindings.shared
        b.resetToDefaults()
        XCTAssertEqual(b.actions(for: [13], armed: false, gliding: false), [.gearReverse])
        XCTAssertEqual(b.actions(for: [13], armed: false, gliding: true), [.pitchUp])
        XCTAssertEqual(b.actions(for: [14], armed: true, gliding: true), [.pitchDown])
    }

    func testToggleAddsAndRemoves() {
        let b = Bindings.shared
        b.resetToDefaults()
        b.toggle(.horn, button: 7)
        XCTAssertEqual(b.buttons(.horn), [20, 7])
        b.toggle(.horn, button: 20)
        XCTAssertEqual(b.buttons(.horn), [7])
        b.resetToDefaults()
        XCTAssertEqual(b.buttons(.horn), [20])
    }
}
