import SwiftInference
import Testing

@Test func linesAreScaleAndRotationInvariant() throws {
  let model = try StrokeClassifier()
  #expect(try model.predict([Point(10, 12), Point(10, 9)]) == "line")
  #expect(try model.predict([Point(-2, 0), Point(4, 0)]) == "line")
}
@Test func rectangleHasClosure() throws {
  let shape = [Point(0, 0), Point(3, 0), Point(3, 2), Point(0, 2), Point(0, 0)]
  #expect(try StrokeClassifier().predict(shape) == "loop")
}
@Test func repeatedTeeth() throws {
  let points = (0...6).map { Point(Double($0), $0.isMultiple(of: 2) ? 0 : 2) }
  #expect(try StrokeClassifier().predict(points) == "zigzag")
}
@Test func rejectDegenerateInput() throws {
  let model = try StrokeClassifier()
  for path in [[], [Point(0, 0)], [Point(1, 2), Point(1, 2)], [Point(.nan, 0), Point(0, 0)]] {
    #expect(throws: StrokeError.invalidPath) { try model.predict(path) }
  }
}

@Test func documentsRetracedLineBlindSpot() throws {
  // A future model with a reject class should change this expectation.
  let path = [Point(0, 0), Point(4, 0), Point(0, 0)]
  #expect(try StrokeClassifier().predict(path) == "loop")
}
