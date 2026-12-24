import CreateML
import Foundation
import TabularData

// The model sees only two geometric ratios, not absolute position or screen size.
// All training strokes are generated here. No gesture recordings or external data.
var direct = [Double]()
var spread = [Double]()
var labels = [String]()

func add(_ label: String, _ points: [(Double, Double)]) {
  func distance(_ a: (Double, Double), _ b: (Double, Double)) -> Double {
    hypot(b.0 - a.0, b.1 - a.1)
  }
  let length = zip(points, points.dropFirst()).reduce(0.0) { $0 + distance($1.0, $1.1) }
  let start = points[0]
  direct.append(distance(start, points.last!) / length)
  spread.append(points.map { distance(start, $0) }.max()! / length)
  labels.append(label)
}

for i in 1...80 {
  let variation = Double(i) / 80.0
  let t = (0...40).map { Double($0) / 40.0 }
  add("line", t.map { ($0, sin(.pi * $0) * variation * 0.23) })
  let arc = Double.pi * (2 - variation * 0.27)
  add("loop", t.map { (cos(arc * $0), sin(arc * $0) * (0.6 + variation)) })
  add("zigzag", t.map { ($0, sin(4 * .pi * $0) * (0.14 + variation * 0.16)) })
}

var frame = DataFrame()
frame.append(column: Column(name: "direct", contents: direct))
frame.append(column: Column(name: "spread", contents: spread))
frame.append(column: Column(name: "shape", contents: labels))
let tree = try MLDecisionTreeClassifier(
  trainingData: frame, targetColumn: "shape",
  parameters: .init(validation: .none))
let destination = URL(fileURLWithPath: CommandLine.arguments[1])
try tree.write(to: destination)
print("Wrote a classifier from \(labels.count) synthetic strokes.")
