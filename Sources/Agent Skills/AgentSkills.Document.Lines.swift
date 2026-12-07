extension AgentSkills.Document {
    /// The lines of a text, ended by `\n`, `\r\n` or `\r`, read in place: as `split` with empty pieces kept, so a
    /// text that ends in a line break has an empty last line.
    struct Lines: IteratorProtocol {
        let text: Substring
        /// Where the next line starts; nil once the last line was read.
        private(set) var start: Swift::String.Index?

        init(_ text: Substring) {
            self.text = text
            self.start = text.startIndex
        }

        mutating func next() -> Substring? {
            guard let start else { return nil }
            guard let end = text[start...].firstIndex(where: Self.isBreak) else {
                self.start = nil
                return text[start...]
            }
            self.start = text.index(after: end)
            return text[start..<end]
        }

        /// The number of lines, not counting the empty line after a final line break.
        static func count(in text: Substring) -> Swift::Int {
            let breaks = text.count(where: isBreak)
            return text.last.map(isBreak) == false ? breaks + 1 : breaks
        }

        static func isBreak(_ character: Swift::Character) -> Swift::Bool {
            character == "\n" || character == "\r\n" || character == "\r"
        }
    }
}
