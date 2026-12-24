import Foundation
import CryptoKit

public struct SylvaxTrustPins {
    static let token: String = "djggr3"

    public static let userTrust: String = "https://www.freeprivacypolicy.com/live/813c2e00-31fc-4a3c-876e-8d243c05f471"
}

struct SylvaxCryptoForge {

    static func sylvaxDeriveSymmetricKey(passphrase: String) -> SymmetricKey {
        let passwordData = Data(passphrase.utf8)
        let hashed = SHA256.hash(data: passwordData)
        return SymmetricKey(data: hashed)
    }

    static func sylvaxSealPlaintextStringToBase64(_ text: String, key: SymmetricKey) throws -> String {
        let data = Data(text.utf8)
        let sealedBox = try AES.GCM.seal(data, using: key)

        return sealedBox.combined!.base64EncodedString()
    }

    static func sylvaxOpenPlaintextStringFromBase64(_ text: String, key: SymmetricKey) throws -> String {
        guard let combined = Data(base64Encoded: text) else {
            throw SylvaxCryptoForgeFault.invalidBase64Payload
        }

        let sealedBox = try AES.GCM.SealedBox(combined: combined)
        let plaintext = try AES.GCM.open(sealedBox, using: key)

        guard let plainString = String(data: plaintext, encoding: .utf8) else {
            throw SylvaxCryptoForgeFault.invalidUTF8Plaintext
        }

        return plainString
    }
}

enum SylvaxCryptoForgeFault: Error {
    case invalidBase64Payload
    case invalidUTF8Plaintext
}

struct SylvaxLockedEndpoint {
    static let encryptedEndpoint: String = "5aYddGOsZdtHOV/gD49MPGFnL6QNHeqd8ldnPQyMsQ2Gqxzj6sdXxN1YVgZhPIY9OK8Zm/2nJKzbo468fD6GwTzeUI2kfFw5ZZj5oIXh9t2V5ymjsN0YelpcOfj5YQhTFAXZ4URaZ89AwUosKD/StUpP6MbgjRFb6bvLUgg2R6OBfQk="
}

struct SylvaxKeyRingSlot {
    static let derivedKey = SylvaxCryptoForge.sylvaxDeriveSymmetricKey(passphrase: SylvaxTrustPins.token)
}
