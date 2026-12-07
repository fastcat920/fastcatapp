import Foundation

enum NativeNodeCountry {
  struct Rule: Decodable { let flag: String; let phrases: [String]; let codes: [String] }
  private static let rules: [Rule] = {
    guard let url = Bundle.main.url(forResource: "countries", withExtension: "json", subdirectory: "FlutterUI"), let data = try? Data(contentsOf: url) else { return [] }
    return (try? JSONDecoder().decode([Rule].self, from: data)) ?? []
  }()
  static func flag(_ name: String, rules: [Rule]? = nil) -> String {
    let scalars = Array(name.unicodeScalars)
    if scalars.count > 1 {
      for index in 0..<(scalars.count - 1) where (0x1f1e6...0x1f1ff).contains(scalars[index].value) && (0x1f1e6...0x1f1ff).contains(scalars[index + 1].value) {
        return String(scalars[index]) + String(scalars[index + 1])
      }
    }
    let normalized = name.uppercased()
    let tokens = Set(normalized.components(separatedBy: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789").inverted).filter { !$0.isEmpty })
    return (rules ?? self.rules).first { $0.phrases.contains(where: normalized.contains) || !$0.codes.filter(tokens.contains).isEmpty }?.flag ?? "🌐"
  }
}
