#if Interface
    public import ISO_9075_3

    extension ISO.`9075`.`3` {
        public enum Laws {}
    }

    extension ISO.`9075`.`3`.Laws {

        public static func columns<Row: ISO.`9075`.`3`.Row & ~Escapable>(_ row: borrowing Row) -> Bool {
            let names = row.columns
            do throws(ISO.`9075`.`3`.Error) {
                for index in names.indices {
                    _ = try row.value(at: Ordinal(UInt(index)))
                }
            } catch {
                return false
            }
            do throws(ISO.`9075`.`3`.Error) {
                _ = try row.value(at: Ordinal(UInt(names.count)))
                return false
            } catch {
                return row.columns == names
            }
        }
    }

    extension ISO.`9075`.`3`.Laws {

        public static func one<Connection: ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable, Value: Equatable>(
            _ connection: borrowing Connection,
            _ statement: ISO.`9075`.`2`.Rendering,
            decode: (Connection.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> Bool {
            let first = try connection.fetchOne(statement, decode: decode)
            return try first == connection.fetchAll(statement, decode: decode).first
        }

        public static func each<Connection: ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable, Value: Equatable>(
            _ connection: borrowing Connection,
            _ statement: ISO.`9075`.`2`.Rendering,
            stoppingAt count: Cardinal,
            decode: (Connection.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> Bool {
            var visited: [Value] = []
            do throws(ISO.`9075`.`3`.Failure<Never>) {
                try connection.fetchEach(statement, decode: decode) { (value: Value) -> ISO.`9075`.`3`.Iteration in
                    visited.append(value)
                    return visited.count < Int(clamping: count) ? .proceed : .stop
                }
            } catch {
                switch error {
                case .database(let failure): throw failure
                }
            }
            return try visited == Array(connection.fetchAll(statement, decode: decode).prefix(Swift.max(Int(clamping: count), 1)))
        }
    }

    extension ISO.`9075`.`3`.Laws {

        public struct Refusal: Swift.Error, Equatable {
            public init() {}
        }

        public static func passes<Reader: ISO.`9075`.`3`.Reader>(_ reader: Reader) async -> Bool {
            do throws(ISO.`9075`.`3`.Failure<Refusal>) {
                let value = try await reader.read { (_: borrowing Reader.Connection) throws(Refusal) -> Int in 1 }
                guard value == 1 else { return false }
            } catch {
                return false
            }
            do throws(ISO.`9075`.`3`.Failure<Refusal>) {
                _ = try await reader.read { (_: borrowing Reader.Connection) throws(Refusal) -> Int in throw Refusal() }
                return false
            } catch {
                return error == .body(Refusal())
            }
        }
    }

    extension ISO.`9075`.`3`.Laws {

        public static func rollback<Database: ISO.`9075`.`3`.Database, Value: Equatable & Sendable>(
            _ database: Database,
            _ statement: ISO.`9075`.`2`.Rendering,
            observing query: ISO.`9075`.`2`.Rendering,
            decode: @escaping @Sendable (Database.Connection.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) async throws(ISO.`9075`.`3`.Error) -> Bool {
            let before = try await observation(of: database, query, decode: decode)
            _ = try await database.withRollback { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Cardinal in
                try connection.execute(statement)
            }
            return try await observation(of: database, query, decode: decode) == before
        }

        public static func atomic<Database: ISO.`9075`.`3`.Database, Value: Equatable & Sendable>(
            _ database: Database,
            _ statement: ISO.`9075`.`2`.Rendering,
            observing query: ISO.`9075`.`2`.Rendering,
            decode: @escaping @Sendable (Database.Connection.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) async throws(ISO.`9075`.`3`.Error) -> Bool {
            let before = try await observation(of: database, query, decode: decode)
            do throws(ISO.`9075`.`3`.Failure<Refusal>) {
                _ = try await database.write { (connection: borrowing Database.Connection) throws(Refusal) -> Int in
                    do throws(ISO.`9075`.`3`.Error) {
                        _ = try connection.execute(statement)
                    } catch {
                        return 0
                    }
                    throw Refusal()
                }
                return false
            } catch {
                guard error == .body(Refusal()) else { return false }
            }
            return try await observation(of: database, query, decode: decode) == before
        }

        private static func observation<Database: ISO.`9075`.`3`.Database, Value: Sendable>(
            of database: Database,
            _ query: ISO.`9075`.`2`.Rendering,
            decode: @escaping @Sendable (Database.Connection.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) async throws(ISO.`9075`.`3`.Error) -> [Value] {
            try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> [Value] in
                try connection.fetchAll(query, decode: decode)
            }
        }
    }
#endif
