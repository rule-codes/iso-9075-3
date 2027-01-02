#if Interface
    import ISO_9075_3
    import ISO_9075_3_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension `ISO 9075 Call-Level Interface Tests` {
        @Suite struct `Every conformer keeps the laws` {
            let rows = [
                Row(columns: ["title"], values: [.text("Groceries")]),
                Row(columns: ["title"], values: [.text("Call mom")]),
            ]
            let query = ISO.`9075`.`2`.Rendering(sql: #"SELECT "title" FROM "reminders" WHERE "isCompleted" = $1"#, values: [.bool(true)])

            @Test func `a row reads each of its columns and no more`() {
                #expect(ISO.`9075`.`3`.Laws.columns(rows[0]))
                #expect(!ISO.`9075`.`3`.Laws.columns(Row(columns: ["title", "body"], values: [.null])))
            }

            @Test func `fetching one and visiting row by row agree with fetching all`() throws {
                let connection = Recording(rows: rows)

                #expect(try ISO.`9075`.`3`.Laws.one(connection, query) { row throws(ISO.`9075`.`3`.Error) in try row.value(at: 0) })
                #expect(try ISO.`9075`.`3`.Laws.each(connection, query, stoppingAt: 1) { row throws(ISO.`9075`.`3`.Error) in try row.value(at: 0) })
                #expect(try ISO.`9075`.`3`.Laws.each(connection, query, stoppingAt: 5) { row throws(ISO.`9075`.`3`.Error) in try row.value(at: 0) })
            }

            @Test(.hang) func `a read gives the body's value and the body's error`() async {
                #expect(await ISO.`9075`.`3`.Laws.passes(Journal()))
            }

            @Test(.hang) func `a rolled back or failed write changes nothing`() async throws {
                let journal = Journal()
                let statement = ISO.`9075`.`2`.Rendering(sql: "DELETE FROM \"a\"", values: [])
                let all = ISO.`9075`.`2`.Rendering(sql: "SELECT 1", values: [])

                #expect(
                    try await ISO.`9075`.`3`.Laws.rollback(journal, statement, observing: all) { row throws(ISO.`9075`.`3`.Error) in
                        try row.value(named: "sql")
                    }
                )
                #expect(
                    try await ISO.`9075`.`3`.Laws.atomic(journal, statement, observing: all) { row throws(ISO.`9075`.`3`.Error) in
                        try row.value(named: "sql")
                    }
                )
            }
        }
    }
#endif
