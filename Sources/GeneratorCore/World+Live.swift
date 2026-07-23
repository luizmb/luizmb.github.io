import Foundation
import Hourglass

extension World {
    public static let live = World(
        currentDate: { WallClock().now.date },
        createDirectory: { path in
            Result { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) }
                .mapError { GeneratorError.directoryCreationFailed(path: path, reason: $0.localizedDescription) }
        },
        writeFile: { path, contents in
            Result { try contents.write(toFile: path, atomically: true, encoding: .utf8) }
                .mapError { GeneratorError.fileWriteFailed(path: path, reason: $0.localizedDescription) }
        }
    )
}
