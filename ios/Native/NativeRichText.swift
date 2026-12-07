import SwiftUI

/// Renders the supported plan-description markup as text, without a web view,
/// scripts, remote images, or fixed-height clipping.
enum NativeRichTextParser {
  struct Run {
    var text: String
    var bold = false
    var italic = false
    var underline = false
    var strikethrough = false
    var heading = false
    var color: String?
    var link: URL?
    var fontSize: Double?
  }
  static func parse(_ source: String, notice: Bool = false) -> [Run] {
    guard let regex = try? NSRegularExpression(pattern: "<[^>]+>|[^<]+") else { return [Run(text: source)] }
    let html = source.range(of: "<[A-Za-z][^>]*>", options: .regularExpression) != nil
    var runs: [Run] = [], styles: [(tag: String, run: Run)] = []
    var ignored: String?
    func append(_ text: String) {
      guard !text.isEmpty else { return }
      var run = styles.last?.run ?? Run(text: "")
      run.text = entities(text); runs.append(run)
    }
    func newline() { if !runs.isEmpty && runs.last?.text.hasSuffix("\n") != true { append("\n") } }
    let matches = regex.matches(in: source, range: NSRange(source.startIndex..., in: source))
    let blockPattern = "^</?(?:p|div|h[1-6]|ul|ol|li|hr|blockquote|pre|table|tr)(?:[\\s/>])"
    func token(at index: Int) -> String? {
      guard matches.indices.contains(index), let range = Range(matches[index].range, in: source) else { return nil }
      return String(source[range])
    }
    for (index, match) in matches.enumerated() {
      guard let range = Range(match.range, in: source) else { continue }
      let value = String(source[range])
      guard value.hasPrefix("<") else {
        if ignored == nil {
          let formattingOnly = value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && value.contains("\n")
          let structuralWhitespace = formattingOnly && (!notice || [index - 1, index + 1].contains {
            token(at: $0)?.range(of: blockPattern, options: [.regularExpression, .caseInsensitive]) != nil
          })
          if !structuralWhitespace {
            // HTML source indentation is not a rendered paragraph break.
            // Keep explicit <br>/block breaks and plain Markdown line breaks.
            var text = html && !notice ? value.replacingOccurrences(of: "[\\t\\r\\n ]+", with: " ", options: .regularExpression) : value
            if html && notice {
              text = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
              text = text.replacingOccurrences(of: "[\\t ]*\\n[\\t ]*", with: "\n", options: .regularExpression)
            }
            if html && (runs.isEmpty || runs.last?.text.hasSuffix("\n") == true) { text = String(text.drop(while: { $0 == " " })) }
            append(text)
          }
        }
        continue
      }
      let inner = String(value.dropFirst().dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
      let closing = inner.hasPrefix("/")
      let tag = inner.trimmingCharacters(in: CharacterSet(charactersIn: "/")).split(whereSeparator: { $0.isWhitespace || $0 == "/" }).first.map(String.init)?.lowercased() ?? ""
      if let active = ignored { if closing && tag == active { ignored = nil }; continue }
      if tag == "script" || tag == "style" { if !closing { ignored = tag }; continue }
      if tag == "br" { append("\n"); continue }
      if notice && tag == "hr" { newline(); append("────────"); newline(); continue }
      if ["p", "div", "li", "ul", "ol", "h1", "h2", "h3", "h4", "h5", "h6", "blockquote", "pre", "tr"].contains(tag) { newline() }
      if notice && ["td", "th"].contains(tag) && !closing { if !runs.isEmpty && runs.last?.text.hasSuffix("\n") != true { append("  ") } }
      if closing {
        if let index = styles.lastIndex(where: { $0.tag == tag }) { styles.removeSubrange(index...) }
        continue
      }
      if tag == "li" { append("• ") }
      var style = styles.last?.run ?? Run(text: "")
      if tag == "strong" || tag == "b" || inner.range(of: "font-weight\\s*:\\s*(bold|[6-9]00)", options: [.regularExpression, .caseInsensitive]) != nil { style.bold = true }
      if tag == "em" || tag == "i" { style.italic = true }
      if notice && ["h1", "h2", "h3", "h4", "h5", "h6"].contains(tag) { style.bold = true; style.heading = true }
      if notice && (tag == "u" || inner.localizedCaseInsensitiveContains("text-decoration: underline")) { style.underline = true }
      if notice && (tag == "s" || tag == "del" || tag == "strike" || inner.localizedCaseInsensitiveContains("line-through")) { style.strikethrough = true }
      if notice && tag == "a",
         let href = inner.range(of: #"href\s*=\s*["']([^"']+)["']"#, options: [.regularExpression, .caseInsensitive]),
         let destination = inner[href].split(separator: "\"").dropFirst().first.map(String.init) ?? inner[href].split(separator: "'").dropFirst().first.map(String.init),
         let url = URL(string: entities(destination)), ["https", "http"].contains(url.scheme?.lowercased() ?? "") {
        style.link = url; style.underline = true
      }
      if let expression = try? NSRegularExpression(pattern: "(?:^|[;\\s\\\"'])color\\s*[:=]\\s*[\\\"']?\\s*(#[0-9a-fA-F]{3,8}|rgba?\\([^)]*\\)|[a-zA-Z]+)", options: .caseInsensitive),
         let color = expression.firstMatch(in: inner, range: NSRange(inner.startIndex..., in: inner)), let range = Range(color.range(at: 1), in: inner) { style.color = String(inner[range]) }
      if notice, let expression = try? NSRegularExpression(pattern: "font-size\\s*:\\s*([0-9]+(?:\\.[0-9]+)?)\\s*(?:px|pt)", options: .caseInsensitive),
         let size = expression.firstMatch(in: inner, range: NSRange(inner.startIndex..., in: inner)),
         let range = Range(size.range(at: 1), in: inner), let points = Double(inner[range]) {
        style.fontSize = min(28, max(11, points))
      }
      if !inner.hasSuffix("/") { styles.append((tag, style)) }
    }
    if !runs.isEmpty {
      runs[0].text = String(runs[0].text.drop(while: { $0.isNewline }))
      runs[runs.count - 1].text = String(runs[runs.count - 1].text.reversed().drop(while: { $0.isNewline }).reversed())
    }
    return runs.filter { !$0.text.isEmpty }.flatMap { markdownRuns($0, notice: notice) }
  }
  // Panel descriptions can mix Markdown emphasis and HTML color spans.
  private static func markdownRuns(_ run: Run, notice: Bool) -> [Run] {
    if notice && run.text.contains("\n") {
      return run.text.split(separator: "\n", omittingEmptySubsequences: false).enumerated().flatMap { index, line -> [Run] in
        var part = run
        part.text = String(line)
        if part.text.range(of: "^#{1,6} +", options: .regularExpression) != nil {
          part.text = part.text.replacingOccurrences(of: "^#{1,6} +", with: "", options: .regularExpression)
          part.bold = true; part.heading = true
        } else if part.text.range(of: "^ *[-*+] +", options: .regularExpression) != nil {
          part.text = part.text.replacingOccurrences(of: "^ *[-*+] +", with: "• ", options: .regularExpression)
        }
        var result = markdownRuns(part, notice: false).flatMap(italicRuns).flatMap(linkRuns)
        if index > 0 { result.insert(Run(text: "\n"), at: 0) }
        return result
      }
    }
    guard let regex = try? NSRegularExpression(pattern: #"(\*\*|__)([^\r\n]+?)\1"#) else { return [run] }
    var result: [Run] = [], cursor = run.text.startIndex
    for match in regex.matches(in: run.text, range: NSRange(run.text.startIndex..., in: run.text)) {
      guard let whole = Range(match.range, in: run.text), let body = Range(match.range(at: 2), in: run.text) else { continue }
      if cursor < whole.lowerBound { var text = run; text.text = String(run.text[cursor..<whole.lowerBound]); result.append(text) }
      var bold = run; bold.text = String(run.text[body]); bold.bold = true; result.append(bold)
      cursor = whole.upperBound
    }
    if cursor < run.text.endIndex { var tail = run; tail.text = String(run.text[cursor...]); result.append(tail) }
    let boldRuns = result.isEmpty ? [run] : result
    guard notice else { return boldRuns }
    return boldRuns.flatMap(italicRuns).flatMap(linkRuns)
  }
  private static func italicRuns(_ item: Run) -> [Run] {
      guard let italicRegex = try? NSRegularExpression(pattern: #"(?<!\*)\*([^*\r\n]+)\*(?!\*)|(?<!_)_([^_\r\n]+)_(?!_)"#) else { return [item] }
      var pieces: [Run] = [], cursor = item.text.startIndex
      for match in italicRegex.matches(in: item.text, range: NSRange(item.text.startIndex..., in: item.text)) {
        guard let whole = Range(match.range, in: item.text) else { continue }
        if cursor < whole.lowerBound { var before = item; before.text = String(item.text[cursor..<whole.lowerBound]); pieces.append(before) }
        let body = Range(match.range(at: 1), in: item.text) ?? Range(match.range(at: 2), in: item.text)
        if let body { var italic = item; italic.text = String(item.text[body]); italic.italic = true; pieces.append(italic) }
        cursor = whole.upperBound
      }
      if cursor < item.text.endIndex { var tail = item; tail.text = String(item.text[cursor...]); pieces.append(tail) }
      return pieces.isEmpty ? [item] : pieces
  }
  private static func linkRuns(_ item: Run) -> [Run] {
    guard let regex = try? NSRegularExpression(pattern: #"\[([^\]]+)\]\((https?://[^)]+)\)"#, options: .caseInsensitive) else { return [item] }
    var pieces: [Run] = [], cursor = item.text.startIndex
    for match in regex.matches(in: item.text, range: NSRange(item.text.startIndex..., in: item.text)) {
      guard let whole = Range(match.range, in: item.text),
            let label = Range(match.range(at: 1), in: item.text),
            let destination = Range(match.range(at: 2), in: item.text),
            let url = URL(string: String(item.text[destination])) else { continue }
      if cursor < whole.lowerBound { var before = item; before.text = String(item.text[cursor..<whole.lowerBound]); pieces.append(before) }
      var link = item; link.text = String(item.text[label]); link.link = url; link.underline = true; pieces.append(link)
      cursor = whole.upperBound
    }
    if cursor < item.text.endIndex { var tail = item; tail.text = String(item.text[cursor...]); pieces.append(tail) }
    return pieces.isEmpty ? [item] : pieces
  }
  static func entities(_ source: String) -> String {
    var result = source
    if let regex = try? NSRegularExpression(pattern: "&#(x[0-9a-fA-F]+|[0-9]+);") {
      for match in regex.matches(in: result, range: NSRange(result.startIndex..., in: result)).reversed() {
        guard let range = Range(match.range, in: result), let body = Range(match.range(at: 1), in: result) else { continue }
        let text = String(result[body]); let code = text.hasPrefix("x") ? UInt32(text.dropFirst(), radix: 16) : UInt32(text)
        if let code, let scalar = UnicodeScalar(code) { result.replaceSubrange(range, with: String(scalar)) }
      }
    }
    for (entity, text) in [("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&apos;", "'"), ("&nbsp;", " "), ("&amp;", "&")] { result = result.replacingOccurrences(of: entity, with: text) }
    return result
  }
  static func rgba(_ value: String) -> [Double]? {
    let value = value.lowercased().trimmingCharacters(in: .whitespaces)
    let named: [String: String] = ["red": "#ff0000", "blue": "#0000ff", "green": "#008000", "orange": "#ffa500", "purple": "#800080", "yellow": "#ffff00", "black": "#000000", "white": "#ffffff", "gray": "#808080", "grey": "#808080"]
    let hex = named[value] ?? value
    if hex.hasPrefix("#") {
      var digits = String(hex.dropFirst())
      if digits.count == 3 { digits = digits.map { "\($0)\($0)" }.joined() }
      guard digits.count == 6 || digits.count == 8, let number = UInt32(digits, radix: 16) else { return nil }
      let rgb = digits.count == 8 ? number >> 8 : number
      return [Double((rgb >> 16) & 255) / 255, Double((rgb >> 8) & 255) / 255, Double(rgb & 255) / 255, digits.count == 8 ? Double(number & 255) / 255 : 1]
    }
    if value.hasPrefix("rgb"), let open = value.firstIndex(of: "("), let close = value.lastIndex(of: ")") {
      let values = value[value.index(after: open)..<close].split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
      guard values.count == 3 || values.count == 4, values.prefix(3).allSatisfy({ (0...255).contains($0) }) else { return nil }
      return values.prefix(3).map { $0 / 255 } + [values.count == 4 ? min(1, max(0, values[3])) : 1]
    }
    return nil
  }
}

struct NativeRichText: View {
  let html: String
  var centered = false
  var lineHeightMultiplier: CGFloat = 1
  var notice = false
  @ScaledMetric(relativeTo: .body) private var scale = 1
  private var content: AttributedString {
    var result = AttributedString()
    for run in NativeRichTextParser.parse(html, notice: notice) {
      var text = AttributedString(run.text)
      let font = Font.system(size: (run.fontSize ?? (run.heading ? 18 : 14)) * min(1.4, scale), weight: run.bold ? .bold : .regular)
      text.font = run.italic ? font.italic() : font
      if run.underline { text.underlineStyle = .single }
      if run.strikethrough { text.strikethroughStyle = .single }
      if let link = run.link { text.link = link; text.foregroundColor = .accentColor }
      if let color = run.color.flatMap(NativeRichTextParser.rgba) { text.foregroundColor = Color(red: color[0], green: color[1], blue: color[2], opacity: color[3]) }
      result.append(text)
    }
    return result
  }
  var body: some View {
    Text(content).lineSpacing(14 * min(1.4, scale) * 1.2 * max(0, lineHeightMultiplier - 1)).multilineTextAlignment(.leading)
      .fixedSize(horizontal: false, vertical: true)
      .frame(maxWidth: centered ? nil : .infinity, alignment: .leading)
      .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
  }
}
