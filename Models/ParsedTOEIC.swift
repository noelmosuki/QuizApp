import Foundation

struct ParsedTOEIC {
    let body: String
    let question: String
    let choices: [String]  // ["(A) ...", "(B) ...", "(C) ...", "(D) ..."]
    let choiceKeys: [String] = ["A", "B", "C", "D"]
}

extension QuizItem {
    func parseTOEIC() -> ParsedTOEIC {
        let text = word
        let choicePattern = #"\(([A-D])\)\s"#
        let regex = try? NSRegularExpression(pattern: choicePattern)
        let nsText = text as NSString
        let matches = regex?.matches(in: text, range: NSRange(location: 0, length: nsText.length)) ?? []

        guard matches.count >= 4,
              let firstChoiceStart = matches.first.map({ $0.range.location }) else {
            return ParsedTOEIC(body: text, question: "", choices: [])
        }

        // 選択肢より前のテキストを本文＋問いに分割
        let beforeChoices = nsText.substring(to: firstChoiceStart)
        let lines = beforeChoices.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }

        // 最後の行を問いとして扱う
        let question = lines.last ?? ""
        let body = lines.dropLast().joined(separator: "\n")

        // 選択肢を分割
        var choices: [String] = []
        for i in 0..<matches.count {
            let start = matches[i].range.location
            let end = i + 1 < matches.count ? matches[i + 1].range.location : nsText.length
            let choiceText = nsText.substring(with: NSRange(location: start, length: end - start))
                .trimmingCharacters(in: .whitespacesAndNewlines)
            choices.append(choiceText)
        }

        return ParsedTOEIC(body: body, question: question, choices: choices)
    }
}
