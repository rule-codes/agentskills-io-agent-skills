import Agent_Skills
import Testing

enum `AgentSkills.Document Tests` {}

extension `AgentSkills.Document Tests` {
    @Suite
    struct Test {
        @Suite
        struct Unit {
            @Test
            func `parses canonical scalar metadata`() throws {
                let document = try AgentSkills.Document(
                    source: """
                        ---
                        name: example-skill
                        description: Apply when validating an example.
                        ---

                        # Example
                        """,
                    expectedName: "example-skill"
                )

                #expect(document.name == "example-skill")
                #expect(document.description == "Apply when validating an example.")
                #expect(document.body.contains("# Example"))
            }

            @Test
            func `parses canonical block description`() throws {
                let document = try AgentSkills.Document(
                    source: """
                        ---
                        name: example-skill
                        description: |
                          First line.
                          Apply when the second line is relevant.
                        ---

                        # Example
                        """
                )

                #expect(
                    document.description
                        == "First line.\nApply when the second line is relevant."
                )
            }

            @Test
            func `rejects routing metadata`() {
                #expect(throws: AgentSkills.Document.Error.invalidField("requires")) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: example-skill
                            description: Example.
                            requires: another-skill
                            ---
                            # Example
                            """
                    )
                }
            }

            @Test
            func `rejects a directory name mismatch`() {
                #expect(
                    throws: AgentSkills.Document.Error.mismatchedName(
                        expected: "expected-skill",
                        actual: "example-skill"
                    )
                ) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: example-skill
                            description: Example.
                            ---
                            # Example
                            """,
                        expectedName: "expected-skill"
                    )
                }
            }

            @Test
            func `rejects duplicate metadata`() {
                #expect(throws: AgentSkills.Document.Error.duplicateField("description")) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: example-skill
                            description: First.
                            description: Second.
                            ---
                            # Example
                            """
                    )
                }
            }

            @Test
            func `rejects missing canonical metadata`() {
                #expect(throws: AgentSkills.Document.Error.missingField("description")) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: example-skill
                            ---
                            # Example
                            """
                    )
                }
            }

            @Test
            func `rejects invalid names`() {
                #expect(throws: AgentSkills.Document.Error.invalidName("Example_Skill")) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: Example_Skill
                            description: Example.
                            ---
                            # Example
                            """
                    )
                }
            }

            @Test
            func `rejects markup in the boot description`() {
                #expect(throws: AgentSkills.Document.Error.descriptionContainsMarkup) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: example-skill
                            description: Use <example> markup.
                            ---
                            # Example
                            """
                    )
                }
            }

            @Test
            func `rejects an empty body`() {
                #expect(throws: AgentSkills.Document.Error.emptyBody) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: example-skill
                            description: Example.
                            ---

                            """
                    )
                }
            }
        }

        @Suite
        struct `Edge Case` {
            @Test
            func `rejects descriptions over the byte limit`() {
                let description = Swift::String(repeating: "x", count: 1_025)
                #expect(throws: AgentSkills.Document.Error.descriptionIsTooLong) {
                    _ = try AgentSkills.Document(
                        source: """
                            ---
                            name: example-skill
                            description: \(description)
                            ---
                            # Example
                            """
                    )
                }
            }

            @Test
            func `normalizes CRLF line endings`() throws {
                let document = try AgentSkills.Document(
                    source:
                        "---\r\nname: example-skill\r\ndescription: Example.\r\n---\r\n# Example\r\n"
                )

                #expect(document.body == "# Example\n")
            }

            @Test
            func `rejects a context-heavy skill hub`() {
                let source =
                    ([
                        "---",
                        "name: example-skill",
                        "description: Example.",
                        "---",
                    ] + Array(repeating: "# Detailed rule", count: 497)).joined(separator: "\n")
                    + "\n"

                #expect(
                    throws: AgentSkills.Document.Error.tooManyLines(actual: 501, maximum: 500)
                ) {
                    _ = try AgentSkills.Document(source: source)
                }
            }
        }

        @Suite
        struct Integration {
            @Test
            func `validates a full skill document against its directory name`() throws {
                let source = """
                    ---
                    name: example-skill
                    description: |
                      Validates the canonical example.
                      Apply when the example is relevant.
                    ---

                    # Example

                    Body prose with a rule.
                    """

                let document = try AgentSkills.Document(
                    source: source,
                    expectedName: "example-skill"
                )

                #expect(document.name == "example-skill")
                #expect(document.body.contains("Body prose with a rule."))
            }
        }
    }
}
