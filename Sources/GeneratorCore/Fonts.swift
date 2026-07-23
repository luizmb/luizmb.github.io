import CoreFP
import CoreFPOperators
import DataStructure
import DataStructureOperators
import Foundation

let fontFileNames = ["JetBrainsMono-Regular.ttf", "JetBrainsMono-Bold.ttf", "JetBrainsMono-Italic.ttf", "NOTICE.txt"]

public func writeFonts(into directory: String) -> Reader<World, Result<Void, GeneratorError>> {
    Reader<World, Result<Void, GeneratorError>>.asks { world in
        world.createDirectory(directory) >>- {
            fontFileNames.reduce(Result<Void, GeneratorError>.success(())) { result, fileName in
                result >>- { copyFont(fileName, into: directory, using: world) }
            }
        }
    }
}

func copyFont(_ fileName: String, into directory: String, using world: World) -> Result<Void, GeneratorError> {
    let resourceName = (fileName as NSString).deletingPathExtension
    let resourceExtension = (fileName as NSString).pathExtension
    guard let sourceURL = Bundle.module.url(forResource: resourceName, withExtension: resourceExtension, subdirectory: "Fonts") else {
        return .failure(.fileCopyFailed(from: fileName, to: "\(directory)/\(fileName)", reason: "font resource not found in bundle"))
    }
    return world.copyFile(sourceURL.path, "\(directory)/\(fileName)")
}
