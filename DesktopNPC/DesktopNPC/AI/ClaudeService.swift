import Foundation

enum ClaudeServiceError: Error {
    case missingAPIKey
    case requestFailed(String)
}

final class ClaudeService {
    private let model = "claude-haiku-4-5-20251001"
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    func generateLine(prompt: String) async throws -> String {
        guard let apiKey = KeychainHelper.load(), !apiKey.isEmpty else {
            throw ClaudeServiceError.missingAPIKey
        }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 80,
            "messages": [
                ["role": "user", "content": prompt]
            ]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let raw = String(data: data, encoding: .utf8) ?? "unknown error"
            throw ClaudeServiceError.requestFailed(raw)
        }

        let decoded = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        return decoded.content.first?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? "..."
    }
}

private struct ClaudeResponse: Decodable {
    struct Block: Decodable { let text: String }
    let content: [Block]
}
