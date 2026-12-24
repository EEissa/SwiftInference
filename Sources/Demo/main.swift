import Foundation
import SwiftInference

do {
  let model = try StrokeClassifier()
  let samples: [(String, [Point])] = [
    ("diagonal", [Point(0, 0), Point(2, 2), Point(5, 5)]),
    ("square", [Point(0, 0), Point(0, 2), Point(2, 2), Point(2, 0), Point(0, 0)]),
    ("teeth", [Point(0, 0), Point(1, 2), Point(2, 0), Point(3, 2), Point(4, 0)]),
    ("out and back", [Point(0, 0), Point(4, 0), Point(0, 0)]),
  ]
  if CommandLine.arguments.count == 1 {
    for (name, path) in samples { print("\(name) → \(try model.predict(path))") }
  } else {
    let points = try CommandLine.arguments.dropFirst().map { pair -> Point in
      let parts = pair.split(separator: ",", omittingEmptySubsequences: false)
      guard parts.count == 2, let x = Double(parts[0]), let y = Double(parts[1]) else {
        throw StrokeError.invalidPath
      }
      return Point(x, y)
    }
    print(try model.predict(points))
  }

} catch StrokeError.invalidPath {
  FileHandle.standardError.write(
    Data("Expected two or more distinct points, e.g. stroke 0,0 3,4\n".utf8))
  exit(2)
} catch {
  FileHandle.standardError.write(Data("Unable to load the model or classify the stroke.\n".utf8))
  exit(1)
}
