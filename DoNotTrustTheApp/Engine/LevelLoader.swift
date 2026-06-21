//
//  LevelLoader.swift
//  DoNotTrustTheApp
//
//  Phase 2. Reads bundled level JSON, decodes to `[Level]`, and returns them
//  sorted by `id` ascending. Per-file decode (one `Level` per JSON file) so a
//  single corrupt file fails in isolation instead of breaking the whole catalog.
//  See docs/plans/phase-2.md §3.
//
//  Robustness contract: missing folder / zero files -> []. A file that fails to
//  decode is skipped (logged in DEBUG), other files still load. Never `try!`,
//  never `fatalError`, never force-unwrap a bundle URL. Result is cached in
//  memory after the first `loadAllLevels()` call.
//
//  XcodeGen flattens resources by default (no folder reference), so the loader
//  does NOT assume a `Levels/` subdirectory: it enumerates all `*.json` from the
//  bundle root and from a possible `Levels` subdirectory, then sorts by id.
//

import Foundation

final class LevelLoader {

    private let bundle: Bundle
    private var cache: [Level]?

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    /// All successfully decoded levels, sorted by id ascending.
    /// Corrupt/missing files are skipped (logged in DEBUG), never thrown.
    func loadAllLevels() -> [Level] {
        if let cache { return cache }
        let levels = decodeAllLevels()
        cache = levels
        return levels
    }

    /// Convenience: first level by id, or nil if none loaded.
    func firstLevel() -> Level? {
        loadAllLevels().first
    }

    /// Level matching id, or nil.
    func level(withId id: Int) -> Level? {
        loadAllLevels().first { $0.id == id }
    }

    // MARK: - Decoding

    private func decodeAllLevels() -> [Level] {
        let urls = jsonResourceURLs()
        let decoder = JSONDecoder()

        var decoded: [Level] = []
        var seenIds: Set<Int> = []

        for url in urls {
            do {
                let data = try Data(contentsOf: url)
                let level = try decoder.decode(Level.self, from: data)
                guard !seenIds.contains(level.id) else {
                    debugLog("Skipping duplicate level id \(level.id) in \(url.lastPathComponent)")
                    continue
                }
                seenIds.insert(level.id)
                decoded.append(level)
            } catch {
                debugLog("Skipping unreadable/corrupt level file \(url.lastPathComponent): \(error)")
                continue
            }
        }

        return decoded.sorted { $0.id < $1.id }
    }

    /// Enumerate candidate `*.json` resource URLs. Because XcodeGen may flatten
    /// resources into the bundle root OR keep a `Levels/` subdirectory depending
    /// on how the resource is referenced, check both and de-duplicate by path.
    private func jsonResourceURLs() -> [URL] {
        var urls: [URL] = []

        if let subdir = bundle.urls(forResourcesWithExtension: "json", subdirectory: "Levels") {
            urls.append(contentsOf: subdir)
        }
        if let root = bundle.urls(forResourcesWithExtension: "json", subdirectory: nil) {
            urls.append(contentsOf: root)
        }

        // De-duplicate by standardized path (a file can appear in both lookups).
        var seenPaths: Set<String> = []
        var unique: [URL] = []
        for url in urls {
            let key = url.standardizedFileURL.path
            if seenPaths.insert(key).inserted {
                unique.append(url)
            }
        }
        return unique
    }

    private func debugLog(_ message: @autoclosure () -> String) {
        #if DEBUG
        print("[LevelLoader] \(message())")
        #endif
    }
}
