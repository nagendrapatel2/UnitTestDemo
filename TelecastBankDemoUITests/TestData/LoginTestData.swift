import Foundation

struct LoginTestData: Decodable {

    let username: String
    let password: String
    let expectedMessage: String

    static func load() throws -> LoginTestData {

        // Step 1: Locate JSON file
        let bundle = Bundle(for: NewLoginTest.self)

        guard let url = bundle.url(
            forResource: "LoginTestData",
            withExtension: "json"
        ) else {
            throw NSError(
                domain: "TestDataError",
                code: 1001,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "LoginTestData.json file not found"
                ]
            )
        }

        print("JSON File Path: \(url.path)")

        // Step 2: Read JSON file
        let data = try Data(contentsOf: url)

        // Step 3: Print JSON content
        if let jsonString = String(
            data: data,
            encoding: .utf8
        ) {
            print("JSON Content: \(jsonString)")
        }

        // Step 4: Decode JSON
        do {
            let testData = try JSONDecoder().decode(
                LoginTestData.self,
                from: data
            )

            print("JSON Decoding Successful")

            return testData

        } catch {
            print("JSON Decoding Failed: \(error)")
            throw error
        }
    }
}
