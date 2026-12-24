import Foundation

class SylvaxRemoteCopyBroker {

    static let shared = SylvaxRemoteCopyBroker()

    private init() {}

    private lazy var sylvaxDecryptedNotificationEndpointURLString: String = {
        do {
            return try SylvaxCryptoForge.sylvaxOpenPlaintextStringFromBase64(
                SylvaxLockedEndpoint.encryptedEndpoint,
                key: SylvaxKeyRingSlot.derivedKey
            )
        } catch {
            debugPrint("Failed to decrypt URL: \(error)")
            return ""
        }
    }()

    func sylvaxFetchRemoteNotificationTitleBody(completion: @escaping (Result<(String, String), Error>) -> Void) {
        guard let url = URL(string: sylvaxDecryptedNotificationEndpointURLString) else {
            completion(.failure(NSError(domain: "BadURL", code: -1)))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                debugPrint("Request Error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "NoData", code: -1)))
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: String],
                   let title = json["title"],
                   let body = json["body"] {
                    completion(.success((title, body)))
                } else {
                    completion(.failure(NSError(domain: "InvalidJSON", code: -1)))
                }
            } catch {
                debugPrint("Failed to Parse JSON: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }.resume()
    }
}
