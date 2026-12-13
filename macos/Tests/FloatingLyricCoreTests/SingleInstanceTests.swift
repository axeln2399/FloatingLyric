import XCTest
@testable import FloatingLyricCore

final class SingleInstanceTests: XCTestCase {
    private let id = "com.floatinglyric.app"

    func test_noOtherCopyMeansWeRun() {
        let running = [SingleInstance.RunningCopy(pid: 10, bundleID: id),
                       .init(pid: 20, bundleID: "com.apple.finder")]
        XCTAssertNil(SingleInstance.existingCopy(ownPID: 10, ownBundleID: id, running: running))
    }

    func test_anotherCopyWithOurBundleIDIsFound() {
        let running = [SingleInstance.RunningCopy(pid: 10, bundleID: id),
                       .init(pid: 30, bundleID: id)]
        XCTAssertEqual(SingleInstance.existingCopy(ownPID: 10, ownBundleID: id, running: running)?.pid, 30)
    }

    // A copy that has just quit can still be listed for a moment; it must
    // not stop a relaunch.
    func test_terminatedCopyIsIgnored() {
        let running = [SingleInstance.RunningCopy(pid: 10, bundleID: id),
                       .init(pid: 30, bundleID: id, isTerminated: true)]
        XCTAssertNil(SingleInstance.existingCopy(ownPID: 10, ownBundleID: id, running: running))
    }

    // `swift run` has no bundle ID; with nothing to match, never yield.
    func test_noBundleIDNeverYields() {
        let running = [SingleInstance.RunningCopy(pid: 10, bundleID: nil),
                       .init(pid: 30, bundleID: nil)]
        XCTAssertNil(SingleInstance.existingCopy(ownPID: 10, ownBundleID: nil, running: running))
    }
}
