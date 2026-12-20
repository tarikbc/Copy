import XCTest
@testable import CopyCore

final class FilePathTests: XCTestCase {
    func testPastesPathsInCardAndFinderOrder() throws {
        let store = try makeTempStore()
        let board = FakePasteboard()
        func save(_ urls: [URL]) throws -> ClipItem {
            board.putFiles(urls)
            return try store.save(XCTUnwrap(ClipboardMonitor.snapshot(from: board, source: (nil, nil))))
        }
        let folder = try save([XCTUnwrap(URL(string: "file:///Volumes/Work/Caf%C3%A9%20%231/"))])
        let files = try save([URL(fileURLWithPath: "/tmp/literal #1 %20.txt", isDirectory: false),
                              URL(fileURLWithPath: "/tmp/a b.txt", isDirectory: false)])
        XCTAssertEqual(try store.filePathText(for: [folder]), "/Volumes/Work/Café #1")
        XCTAssertEqual(try store.filePathText(for: [files, folder]),
                       "/tmp/literal #1 %20.txt\n/tmp/a b.txt\n/Volumes/Work/Café #1")
        XCTAssertNil(try store.filePathText(for: [folder, store.save(makeText("hello"))]))
        XCTAssertNil(try store.filePathText(for: []))
    }
}
