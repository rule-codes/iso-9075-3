#if Interface
    extension ISO.`9075`.`3`.Diagnostic {
        public struct State: RawRepresentable, Hashable, Sendable {
            public let rawValue: String

            public init?(rawValue: String) {
                guard rawValue.utf8.count == 5, rawValue.utf8.allSatisfy(Self.admits) else { return nil }
                self.rawValue = rawValue
            }

            private init(standard rawValue: String) {
                self.rawValue = rawValue
            }
        }
    }

    extension ISO.`9075`.`3`.Diagnostic.State {
        private static func admits(_ byte: UInt8) -> Bool {
            (0x30...0x39).contains(byte) || (0x41...0x5A).contains(byte)
        }

        public var `class`: Substring { rawValue.prefix(2) }
    }

    extension ISO.`9075`.`3`.Diagnostic.State: CustomStringConvertible {
        public var description: String { rawValue }
    }

    extension ISO.`9075`.`3`.Diagnostic.State {
        public static let connectionException = Self(standard: "08000")
        public static let unableToEstablishConnection = Self(standard: "08001")
        public static let featureNotSupported = Self(standard: "0A000")
        public static let cardinalityViolation = Self(standard: "21000")
        public static let dataException = Self(standard: "22000")
        public static let stringDataRightTruncation = Self(standard: "22001")
        public static let numericValueOutOfRange = Self(standard: "22003")
        public static let integrityConstraintViolation = Self(standard: "23000")
        public static let restrictViolation = Self(standard: "23001")
        public static let invalidTransaction = Self(standard: "25000")
        public static let readOnlyTransaction = Self(standard: "25006")
        public static let serializationFailure = Self(standard: "40001")
        public static let syntaxErrorOrAccessRuleViolation = Self(standard: "42000")
        public static let generalError = Self(standard: "HY000")
        public static let operationCanceled = Self(standard: "HY008")
    }
#endif
