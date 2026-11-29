import LocalAuthentication

enum Authenticator {
    /// Face ID with passcode fallback. Returns false on any error, cancel or unavailability.
    static func authenticate() async -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            return false
        }
        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Unlock Lumen Bank"
            )
        } catch {
            return false
        }
    }
}
