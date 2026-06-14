import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case patch = "PATCH"
    case delete = "DELETE"
}

struct APIEndpoint {
    let path: String
    var method: HTTPMethod = .get
    var queryItems: [URLQueryItem] = []
    var headers: [String: String] = [:]
    var body: Data? = nil

    static let bootstrap = APIEndpoint(path: "/api/v1/mobile/bootstrap")

    static func previewGeneratedPlan(body: Data) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/plan-drafts",
            method: .post,
            body: body
        )
    }

    static func createGeneratedPlan(body: Data) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/plans",
            method: .post,
            body: body
        )
    }

    static func updateTaskStatus(planID: UUID, taskID: UUID, body: Data) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/plans/\(planID.uuidString)/tasks/\(taskID.uuidString)/status",
            method: .patch,
            body: body
        )
    }

    static func updatePurchaseStatus(planID: UUID, itemID: UUID, body: Data) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/plans/\(planID.uuidString)/purchases/\(itemID.uuidString)/status",
            method: .patch,
            body: body
        )
    }

    static func updateWeddingDate(planID: UUID, body: Data) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/plans/\(planID.uuidString)",
            method: .patch,
            body: body
        )
    }

    static func forkTemplate(templateID: UUID, body: Data) -> APIEndpoint {
        APIEndpoint(
            path: "/api/v1/templates/\(templateID.uuidString)/fork",
            method: .post,
            body: body
        )
    }
}

enum APIClientError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int, body: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "API 地址无效。"
        case .invalidResponse:
            return "服务端返回了无法识别的响应。"
        case let .httpError(statusCode, body):
            return "接口请求失败（\(statusCode)）：\(body)"
        }
    }
}

struct APIClient {
    let baseURL: URL
    var session: URLSession = .shared
    var decoder: JSONDecoder = APIClient.makeDecoder()
    var encoder: JSONEncoder = APIClient.makeEncoder()

    func send<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        let (data, _) = try await performRequest(endpoint)
        return try decoder.decode(T.self, from: data)
    }

    func send(_ endpoint: APIEndpoint) async throws {
        _ = try await performRequest(endpoint)
    }

    func jsonBody<T: Encodable>(_ payload: T) throws -> Data {
        try encoder.encode(payload)
    }

    private func performRequest(_ endpoint: APIEndpoint) async throws -> (Data, HTTPURLResponse) {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(normalizedPath(endpoint.path)), resolvingAgainstBaseURL: false) else {
            throw APIClientError.invalidURL
        }
        if !endpoint.queryItems.isEmpty {
            components.queryItems = endpoint.queryItems
        }
        guard let url = components.url else {
            throw APIClientError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if endpoint.body != nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        endpoint.headers.forEach { request.setValue($1, forHTTPHeaderField: $0) }

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIClientError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw APIClientError.httpError(
                statusCode: httpResponse.statusCode,
                body: String(data: data, encoding: .utf8) ?? "unknown error"
            )
        }
        return (data, httpResponse)
    }

    private func normalizedPath(_ path: String) -> String {
        path.hasPrefix("/") ? String(path.dropFirst()) : path
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }

    private static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }
}
