import XCTest
@testable import SharedCore

final class ContentUpdateServiceTests: XCTestCase {
    func testSHA256KnownVector() {
        // "abc" SHA-256
        let data = Data("abc".utf8)
        let hex = ContentUpdateService.sha256Hex(data)
        XCTAssertEqual(
            hex,
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        )
    }

    func testVersionCompare() {
        XCTAssertEqual(ContentUpdateService.compareVersions("1.0.0", "1.0"), .orderedSame)
        XCTAssertEqual(ContentUpdateService.compareVersions("1.0.0", "1.2"), .orderedAscending)
        XCTAssertEqual(ContentUpdateService.compareVersions("2.0", "1.9.9"), .orderedDescending)
    }
}
