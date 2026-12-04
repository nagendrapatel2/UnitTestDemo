import Foundation

final class TestDataLoader {

    static func load<T: Decodable>(
        fileName: String,
        as type: T.Type
    ) throws -> T {

        // Locate JSON in UI Test Bundle
        let bundle = Bundle(for: NewLoginTest.self)

        guard let url = bundle.url(
            forResource: fileName,
            withExtension: "json"
        ) else {
            throw NSError(
                domain: "TestDataError",
                code: 1001,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "\(fileName).json not found"
                ]
            )
        }

        // Read JSON
        let data = try Data(contentsOf: url)

        // Decode JSON
        return try JSONDecoder().decode(
            T.self,
            from: data
        )
    }
    
    // Load password from environment variable
       static func getPassword() throws -> String {

           guard let password = ProcessInfo.processInfo
               .environment["TEST_PASSWORD"],
                 !password.isEmpty else {

               throw NSError(
                   domain: "TestDataError",
                   code: 1002,
                   userInfo: [
                       NSLocalizedDescriptionKey:
                           "TEST_PASSWORD environment variable is missing"
                   ]
               )
           }

           return password
       }
}
