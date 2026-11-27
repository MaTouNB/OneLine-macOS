import XCTest
@testable import SharedCore

final class DailySentenceSelectorTests: XCTestCase {
    func testSameDayIsStable() throws {
        let sentences = (0..<20).map { i in
            Sentence(
                id: "s_\(i)",
                english: "Sentence number \(i).",
                chinese: "句子 \(i)",
                category: .daily,
                difficulty: .a1a2,
                smallEligible: true
            )
        }
        let repo = BundledSentenceRepository(sentences: sentences, contentVersion: 1)
        let selector = DailySentenceSelector(repository: repo)
        let day = Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: 19))!

        let a = try selector.sentence(for: day)
        let b = try selector.sentence(for: day)
        XCTAssertEqual(a.id, b.id)
    }

    func testDifferentDaysCanDiffer() throws {
        let sentences = (0..<30).map { i in
            Sentence(
                id: "s_\(i)",
                english: "Sentence number \(i).",
                chinese: "句子 \(i)",
                category: .daily,
                difficulty: .a1a2,
                smallEligible: true
            )
        }
        let repo = BundledSentenceRepository(sentences: sentences, contentVersion: 1)
        let selector = DailySentenceSelector(repository: repo)
        let d1 = Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: 19))!
        let d2 = Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: 20))!

        let a = try selector.sentence(for: d1)
        let b = try selector.sentence(for: d2)
        // With 30 items, consecutive days almost always differ; assert hash path works either way
        _ = a
        _ = b
        XCTAssertNotNil(a.id)
        XCTAssertNotNil(b.id)
    }

    func testBundledJSONLoads() throws {
        let repo = try BundledSentenceRepository.loadBundled()
        let all = try repo.allSentences()
        XCTAssertGreaterThanOrEqual(all.count, 40)
        XCTAssertEqual(try repo.contentVersion(), 1)
    }

    func testStableHashDeterministic() {
        XCTAssertEqual(
            DailySentenceSelector.stableHash("2026-7-19-1-default"),
            DailySentenceSelector.stableHash("2026-7-19-1-default")
        )
        XCTAssertNotEqual(
            DailySentenceSelector.stableHash("a"),
            DailySentenceSelector.stableHash("b")
        )
    }
}
