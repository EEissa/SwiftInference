import CoreML
import Foundation

public struct Point: Sendable {
  public let x: Double
  public let y: Double
  public init(_ x: Double, _ y: Double) {
    self.x = x
    self.y = y
  }
}

public enum StrokeError: Error { case missingModel, invalidPath, invalidOutput }

/// Create once off the UI thread and reuse for subsequent gestures.
public final class StrokeClassifier {
  private let model: MLModel

  public init() throws {
    guard let url = Bundle.module.url(forResource: "Stroke", withExtension: "mlmodel") else {
      throw StrokeError.missingModel
    }
    let compiled = try MLModel.compileModel(at: url)
    defer { try? FileManager.default.removeItem(at: compiled) }
    let configuration = MLModelConfiguration()
    configuration.computeUnits = .cpuOnly
    model = try MLModel(contentsOf: compiled, configuration: configuration)
  }

  public func predict(_ path: [Point]) throws -> String {
    guard let first = path.first, let last = path.last else { throw StrokeError.invalidPath }
    func distance(_ a: Point, _ b: Point) -> Double { hypot(b.x - a.x, b.y - a.y) }
    var length = 0.0
    var reach = 0.0
    for (a, b) in zip(path, path.dropFirst()) {
      length += distance(a, b)
      reach = max(reach, distance(first, b))
    }
    guard length.isFinite, length > 0 else { throw StrokeError.invalidPath }
    let input = try MLDictionaryFeatureProvider(dictionary: [
      "direct": distance(first, last) / length,
      "spread": reach / length,
    ])
    let result = try model.prediction(from: input)
    guard let label = result.featureValue(for: "shape")?.stringValue else {
      throw StrokeError.invalidOutput
    }
    return label
  }
}
