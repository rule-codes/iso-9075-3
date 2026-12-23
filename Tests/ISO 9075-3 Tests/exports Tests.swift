#if Interface
    import ISO_9075_3
    import Testing

    @Suite
    struct `exports Tests` {

        @Test
        func `a type of part 3 is read at its path through this module`() throws {
            let state = try #require(ISO.`9075`.`3`.Diagnostic.State(rawValue: "40001"))

            #expect(state == .serializationFailure)
        }
    }
#endif
