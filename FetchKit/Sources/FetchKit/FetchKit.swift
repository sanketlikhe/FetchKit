// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation

/**
 
 Make sure your class (or protocol or function) is public or else your project that is importing it won’t be able to access it
 Inside of Xcode, make sure to build the package before publishing to git. This will reveal errors that you otherwise wouldn't have noticed and will save you tons of debugging time
 Test locally before pushing to git (I’ll go into how to do this next)
 
 */


public protocol RequestBuildable {
    func build(httpMethod: HTTPMethod,
               urlString: String,
               parameters: [HTTPParameter]?,
               headers: [HTTPHeader]?,
               body: Data?,
               timeoutInterval: TimeInterval) -> URLRequest?
}

public class RequestBuilder: RequestBuildable {
    private let headerEncoder: HTTPHeaderEncoder
    private let paramEncoder: HTTPParameterEncoder
    
    public init(headerEncoder: HTTPHeaderEncoder = HTTPHeaderEncoderImpl(),
                paramEncoder: HTTPParameterEncoder = HTTPParameterEncoderImpl()) {
        self.headerEncoder = headerEncoder
        self.paramEncoder = paramEncoder
    }
    
    public func build(httpMethod: HTTPMethod,
                      urlString: String,
                      parameters: [HTTPParameter]?,
                      headers: [HTTPHeader]? = nil,
                      body: Data? = nil,
                      timeoutInterval: TimeInterval = 60
    ) -> URLRequest? {
        guard let url = URL(string: urlString) else {
            return nil
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = httpMethod.rawValue
        request.httpBody = body
        request.timeoutInterval = timeoutInterval
        
        if let parameters = parameters {
            try? paramEncoder.encodeParameters(for: &request, with: parameters)
        }
        
        if let headers = headers {
            headerEncoder.encodeHeaders(for: &request, with: headers)
        }
        
        return request
    }
}

public protocol URLResponseValidator {
    func validate(data: Data?, urlResponse: URLResponse?, error: Error?) throws -> Data
}

public struct URLResponseValidatorImpl: URLResponseValidator {
    public init() {}
    
    public func validate(data: Data?, urlResponse: URLResponse?, error: Error?) throws -> Data {
        guard let data else {
            throw NetworkingError.noData
        }
        guard let urlResponse else {
            throw NetworkingError.noResponse
        }
        if let error = error {
            throw NetworkingError.requestFailed(error)
        }
        guard let httpURLResponse = urlResponse as? HTTPURLResponse else {
            throw NetworkingError.noHTTPURLResponse
        }
        
        let errorResponse = httpURLResponse.statusCode
        if errorResponse == 200 {
            return data
        } else {
            throw NetworkingError.noHTTPURLResponse
        }
    }
}
