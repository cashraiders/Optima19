import Foundation
import SwiftParser
import SwiftSyntax

final class CamberCountVisitor: SyntaxVisitor {
    var implementations = 0
    var requirements = 0
    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        if node.body == nil { requirements += 1 }
        else { implementations += 1 }
        return .visitChildren
    }
}
let sourceDirectory = CommandLine.arguments.dropFirst().first ?? "CarTuning"
let base = URL(fileURLWithPath: sourceDirectory, isDirectory: true).standardizedFileURL
guard let files = FileManager.default.enumerator(at: base, includingPropertiesForKeys: nil) else {
    fatalError("Cannot read Swift sources in " + base.path)
}
var implementations = 0
var requirements = 0
var byModule: [String: Int] = [:]
for case let source as URL in files where source.pathExtension == "swift" {
    let tree = Parser.parse(source: try String(contentsOf: source, encoding: .utf8))
    if tree.hasError { fatalError("Syntax errors in " + source.lastPathComponent) }
    let visitor = CamberCountVisitor(viewMode: .sourceAccurate)
    visitor.walk(tree)
    implementations += visitor.implementations
    requirements += visitor.requirements
    byModule[source.deletingLastPathComponent().lastPathComponent, default: 0] += visitor.implementations
}
guard !byModule.isEmpty else { fatalError("No Swift sources in " + base.path) }
for (folder, count) in byModule.sorted(by: { $0.key < $1.key }) { print(folder, count) }
print("IMPLEMENTATIONS", implementations, "PROTOCOL REQUIREMENTS", requirements)
