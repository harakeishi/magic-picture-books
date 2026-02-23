import Foundation

final class OpenAIService: Sendable {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func generateImage(prompt: String, size: String = "1024x1024") async throws -> Data {
        guard let url = URL(string: "https://api.openai.com/v1/images/generations") else {
            throw OpenAIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "gpt-image-1",
            "prompt": prompt,
            "n": 1,
            "size": size,
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenAIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw OpenAIError.apiError(statusCode: httpResponse.statusCode, message: errorBody)
        }

        let imageResponse = try JSONDecoder().decode(ImageGenerationResponse.self, from: data)

        guard let first = imageResponse.data.first else {
            throw OpenAIError.noImageData
        }

        if let b64 = first.b64Json, let imageData = Data(base64Encoded: b64) {
            return imageData
        }

        if let urlString = first.url, let imageURL = URL(string: urlString) {
            let (imageData, _) = try await URLSession.shared.data(from: imageURL)
            return imageData
        }

        throw OpenAIError.noImageData
    }
}

// MARK: - Response Models

struct ImageGenerationResponse: Codable {
    let data: [ImageItem]
}

struct ImageItem: Codable {
    let b64Json: String?
    let url: String?

    enum CodingKeys: String, CodingKey {
        case b64Json = "b64_json"
        case url
    }
}

// MARK: - Errors

enum OpenAIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(statusCode: Int, message: String)
    case noImageData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "無効なURLです"
        case .invalidResponse:
            return "APIからの応答が無効です"
        case .apiError(let statusCode, let message):
            return "APIエラー (\(statusCode)): \(message)"
        case .noImageData:
            return "画像データを取得できませんでした"
        }
    }
}
