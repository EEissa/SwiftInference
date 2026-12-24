# SwiftInference

**What can a tiny Core ML model recognize from just two numbers?**

Draw a stroke as a list of points. A decision tree classifies its geometry locally, on the CPU. The whole training recipe is included. No network or external dataset.

```sh
swift run stroke
swift run stroke 0,0 1,2 2,0 3,2 4,0
swift test
```

| Probe | Prediction from the bundled model |
| --- | --- |
| Straight diagonal | line |
| Closed square | loop |
| Alternating teeth | zigzag |
| Straight out and back | **loop** |

## Why the last prediction is wrong

Both a loop and a retraced line end at the starting point. The model sees endpoint distance and farthest reach, each divided by total path length. This makes the features invariant to location, scale and rotation but loses information about the enclosed area. An out-and-back stroke falls outside the three training classes. The model must still choose one. A next experiment would measure normalized area and evaluate an explicit reject class on real touch data.

## Use in Swift

```swift
import SwiftInference

let classifier = try StrokeClassifier()
let label = try classifier.predict([Point(0,0), Point(1,2), Point(2,0)])
```

Load and reuse one instance on a background queue. The sample compiles the bundled model at initialization. Empty, stationary and nonfinite paths are rejected. The demo expects at least two finite points with positive total length.

## Rebuild the model

On macOS with Xcode, from the repository root, write a candidate to a fresh temporary directory.

```sh
swift Tools/train.swift "$(mktemp -d)/Stroke.mlmodel"
```

The Create ML script generates 80 lines, 80 elliptical arcs and 80 waveforms. It trains a decision tree using all 240 examples. Inspect any candidate before replacing the bundled model and rerun the tests. The test shapes are separate synthetic probes. They do not establish accuracy for handwriting or real-world touch input.

Swift 6 · macOS 13+ training and demo · iOS 16+ library · tested locally on macOS.
