import Foundation
import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder

final class PlainStrings: SyntaxRewriter {
    var converted = 0
    var unsupported: [String] = []

    override func visit(_ node: FunctionCallExprSyntax) -> ExprSyntax {
        guard node.calledExpression.trimmedDescription == "GrowthJournalPigMastication.memoryKeepsake" else {
            return super.visit(node)
        }
        guard node.arguments.count == 1,
              let literal = node.arguments.first?.expression.as(StringLiteralExprSyntax.self),
              let encoded = literal.representedLiteralValue else {
            unsupported.append(String(node.positionAfterSkippingLeadingTrivia.utf8Offset))
            return super.visit(node)
        }
        var value = ""
        for (index, character) in encoded.enumerated() where index.isMultiple(of: 2) {
            value.append(character)
        }
        let replacement = StringLiteralExprSyntax(content: value)
        precondition(replacement.representedLiteralValue == value)
        converted += 1
        return ExprSyntax(replacement.with(\.leadingTrivia, node.leadingTrivia).with(\.trailingTrivia, node.trailingTrivia))
    }
}

guard CommandLine.arguments.count == 3 else { fatalError("Expected source and destination directories") }
let source = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let destination = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
var report: [[String: Any]] = []
for path in try FileManager.default.contentsOfDirectory(at: source, includingPropertiesForKeys: nil).sorted(by: { $0.path < $1.path }) where path.pathExtension == "swift" {
    let tree = Parser.parse(source: try String(contentsOf: path, encoding: .utf8))
    guard !tree.hasError else { fatalError("Source does not parse: \(path.lastPathComponent)") }
    let rewriter = PlainStrings()
    let output = rewriter.rewrite(tree).description
    guard rewriter.unsupported.isEmpty, !Parser.parse(source: output).hasError else {
        fatalError("Cannot safely convert \(path.lastPathComponent)")
    }
    try output.write(to: destination.appendingPathComponent(path.lastPathComponent), atomically: true, encoding: .utf8)
    report.append(["file": path.lastPathComponent, "convertedLiteralCalls": rewriter.converted])
}
let data = try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
FileHandle.standardOutput.write(data)
