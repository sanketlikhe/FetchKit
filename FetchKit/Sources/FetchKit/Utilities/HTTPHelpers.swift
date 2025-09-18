//
//  HTTPHelpers.swift
//  FetchKit
//
//  Created by Sanket Likhe on 9/18/25.
//

import Foundation

//Simple enum to represent HTTP-methods.
public enum HTTPMethod: String {
    case GET, POST, PUT, DELETE
}

public struct HTTPParameter {
    let key: String
    let value: String
}

//most used Dictionary of headers
public enum HTTPHeader {
    case accept(MediaType)
    case acceptCharset(String)
    case acceptEncoding(String)
    case acceptLanguage(String)
    case authorization(AuthorizationType)
    case cacheControl(String)
    case contentLength(String)
    case contentType(MediaType)
    case cookie(String)
    case host(String)
    case ifModifiedSince(String)
    case ifNoneMatch(String)
    case origin(String)
    case referer(String)
    case userAgent(String)
    case custom(key: String, value: String)
    
    var key: String {
        switch self {
        case .accept: return "Accept"
        case .acceptCharset: return "Accept-Charset"
        case .acceptEncoding: return "Accept-Encoding"
        case .acceptLanguage: return "Accept-Language"
        case .authorization: return "Authorization"
        case .cacheControl: return "Cache-Control"
        case .contentLength: return "Content-Length"
        case .contentType: return "Content-Type"
        case .cookie: return "Cookie"
        case .host: return "Host"
        case .ifModifiedSince: return "If-Modified-Since"
        case .ifNoneMatch: return "If-None-Match"
        case .origin: return "Origin"
        case .referer: return "Referer"
        case .userAgent: return "User-Agent"
        case .custom(let key, _): return key
        }
    }
    
    var value: String {
        switch self {
        case .accept(let accept): return accept.value
        case .acceptCharset(let value): return value
        case .acceptEncoding(let value): return value
        case .acceptLanguage(let value): return value
        case .authorization(let authentication): return authentication.value
        case .cacheControl(let value): return value
        case .contentLength(let value): return value
        case .contentType(let contentType): return contentType.value
        case .cookie(let value): return value
        case .host(let value): return value
        case .ifModifiedSince(let value): return value
        case .ifNoneMatch(let value): return value
        case .origin(let value): return value
        case .referer(let value): return value
        case .userAgent(let value): return value
        case .custom(_, let value): return value
        }
    }
}

public enum MediaType {
    case json
    case xml
    case formUrlEncoded
    case custon(String)
    
    var value: String {
        switch self {
        case .json: return "application/json"
        case .xml: return "application/xml"
        case .formUrlEncoded: return "application/x-www-form-urlencoded"
        case .custon(let value): return value
        }
    }
}

public enum AuthorizationType {
    case bearer(String)
    case custom(String)
    
    var value: String {
        switch self {
        case .bearer(let value): return "Bearer \(value)"
        case .custom(let value): return value
        }
    }
}

//HTTPHeaderEncoder allows to pass in a list of HTTPHeader need to add to your URLRequest
public protocol HTTPHeaderEncoder {
    func encodeHeaders(for urlRequest: inout URLRequest, with headers: [HTTPHeader])
}

public struct HTTPHeaderEncoderImpl: HTTPHeaderEncoder {
    public init() {}
    
    public func encodeHeaders(for urlRequest: inout URLRequest, with headers: [HTTPHeader]) {
        for header in headers {
            urlRequest.setValue(header.value, forHTTPHeaderField: header.key)
        }
    }
}

//HTTPParameterEncoder allows to pass in a list of HTTPParameter need to add to your URLRequest.
public protocol HTTPParameterEncoder {
    func encodeParameters(for urlRequest: inout URLRequest, with parameters: [HTTPParameter]) throws
}

public struct HTTPParameterEncoderImpl: HTTPParameterEncoder {
    public init() {}
    public func encodeParameters(for urlRequest: inout URLRequest, with parameters: [HTTPParameter]) throws {
        guard let url = urlRequest.url else {
            throw NetworkingError.noURL
        }
        
        if var urlComponents = URLComponents(url: url, resolvingAgainstBaseURL: false), !parameters.isEmpty {
            urlComponents.queryItems = [URLQueryItem]()
            for param in parameters {
                let queryItem = URLQueryItem(name: param.key, value: "\(param.value)")
                urlComponents.queryItems?.append(queryItem)
            }
            urlRequest.url = urlComponents.url
        }
    }
}


//RequestDecodable — Responsible for decoding your data into any Decodable object
public protocol RequestDecodable {
    func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T
}
    
public struct RequestDecoder: RequestDecodable {
    public init() {}
    public func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw NetworkingError.couldNotParse
        }
    }
}
