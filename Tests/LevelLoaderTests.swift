//
//  LevelLoaderTests.swift
//  DoNotTrustTheAppTests
//
//  Phase 2 [static] unit tests for LevelLoader (plan §9). See the note in
//  EngineTests.swift on why these live in the repo-root `Tests/` folder.
//
//  Loader tests that need real files use the test bundle. A test target that
//  bundles the 3 sample JSON files (or a fixtures copy) must pass `Bundle(for:)`
//  so the loader reads from the test bundle, not the app bundle.
//

import XCTest
@testable import DoNotTrustTheApp

final class LevelLoaderTests: XCTestCase {

    /// The bundle that contains this test class. A test target should bundle the
    /// sample level JSON (or fixture copies) here.
    private var testBundle: Bundle { Bundle(for: type(of: self)) }

    // MARK: loadAllLevels — 3 levels, id-sorted

    func testLoadsThreeLevelsSortedById() {
        let loader = LevelLoader(bundle: testBundle)
        let levels = loader.loadAllLevels()
        // Guard so the suite reports a clear message if the test target did not
        // bundle the JSON fixtures.
        guard levels.count >= 3 else {
            XCTFail("Expected the 3 sample levels to be bundled in the test target; got \(levels.count). Ensure level_001..003.json are resources of the test target.")
            return
        }
        XCTAssertEqual(levels[0].id, 1)
        XCTAssertEqual(levels[1].id, 2)
        XCTAssertEqual(levels[2].id, 3)
        // Sorted ascending overall.
        XCTAssertEqual(levels.map { $0.id }, levels.map { $0.id }.sorted())
    }

    // MARK: level(withId:)

    func testLevelByIdLookup() {
        let loader = LevelLoader(bundle: testBundle)
        XCTAssertEqual(loader.level(withId: 2)?.id, 2)
        XCTAssertNil(loader.level(withId: 99))
    }

    func testFirstLevelIsLowestId() {
        let loader = LevelLoader(bundle: testBundle)
        XCTAssertEqual(loader.firstLevel()?.id, 1)
    }

    // MARK: Missing / empty bundle -> [] and nil, no crash

    func testEmptyBundleReturnsNoLevels() {
        // An empty temp directory turned into a Bundle has no JSON resources.
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent("ldr_empty_\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }

        guard let emptyBundle = Bundle(url: tmp) else {
            // Bundle(url:) can return nil for a bare dir on some platforms; that
            // is itself an acceptable "no levels" path and must not crash.
            return
        }
        let loader = LevelLoader(bundle: emptyBundle)
        XCTAssertTrue(loader.loadAllLevels().isEmpty)
        XCTAssertNil(loader.firstLevel())
    }

    // MARK: Corrupt file is skipped; others still load; no throw

    func testCorruptFileIsSkippedAndOthersLoad() throws {
        // Build a temp bundle dir with one valid level and one corrupt file.
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent("ldr_corrupt_\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }

        let validJSON = """
        {
          "id": 7,
          "title": "Valid",
          "instruction": "x",
          "difficulty": "easy",
          "interaction": "tapButton",
          "visibleElements": [],
          "hiddenRule": "x",
          "correctAction": { "interaction": "tapButton", "targetElementId": "a", "expectedValue": null, "minWaitSeconds": null, "maxWaitSeconds": null },
          "failConditions": [],
          "hint": "x",
          "lesson": "x",
          "taughtMechanic": "x",
          "requiresMemoryFromLevelId": null,
          "allowedMistakesBeforeHint": 2,
          "successMessage": "ok",
          "failureMessage": "no",
          "accessibilityNote": "x",
          "appReviewRisk": "safe",
          "implementationNotes": null
        }
        """
        try validJSON.write(to: tmp.appendingPathComponent("level_valid.json"), atomically: true, encoding: .utf8)
        try "{ this is not valid json".write(to: tmp.appendingPathComponent("level_corrupt.json"), atomically: true, encoding: .utf8)

        guard let bundle = Bundle(url: tmp) else { return }
        let loader = LevelLoader(bundle: bundle)
        let levels = loader.loadAllLevels()
        XCTAssertEqual(levels.count, 1)
        XCTAssertEqual(levels.first?.id, 7)
    }
}
