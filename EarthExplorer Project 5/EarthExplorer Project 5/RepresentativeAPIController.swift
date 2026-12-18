//
//  RepresentativeAPIController.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/16/26.
//


import Foundation

enum OfficeType: String, CaseIterable, Identifiable {
    case representatives = "Representatives"
    case senators = "Senators"

    var id: String { rawValue }
}

struct Representative: Decodable, Identifiable {
    let name: String
    let state: String
    let district: String
    let phone: String?
    let office: String?
    let link: String?
    let party: String?

    var id: String {
        "\(name)-\(state)-\(district)"
    }
}

private struct RepresentativesResponse: Decodable {
    let results: [Representative]
}

private struct ZipResponse: Decodable {
    let representatives: [ZipMember]
    let senators: [ZipMember]
}

private struct ZipMember: Decodable {
    let name: String
    let naturalName: String?
    let state: String
    let party: String?
    let detailUrl: String?
}

enum RepresentativeError: LocalizedError {
    case invalidLocation
    case serviceUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidLocation:
            return "Enter a five-digit ZIP or a state, such as CO or Colorado."
        case .serviceUnavailable:
            return "The representatives services are unavailable. Try again."
        }
    }
}

@MainActor
protocol RepresentativeAPIControllerProtocol {
    func search(
        query: String,
        office: OfficeType
    ) async throws -> [Representative]
}

@MainActor
final class RepresentativeAPIController:
    RepresentativeAPIControllerProtocol {

    func search(
        query: String,
        office: OfficeType
    ) async throws -> [Representative] {

        let input = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).uppercased()

        let isZip = input.count == 5 &&
            input.allSatisfy(\.isNumber)

        let state = stateCode(for: input)

        guard isZip || state != nil else {
            throw RepresentativeError.invalidLocation
        }

        // First try the API from the assignment.
        do {
            return try await originalSearch(
                input: input,
                state: state,
                isZip: isZip,
                office: office
            )
        } catch {
            print("Original API unavailable: \(error)")
        }

        // Try another public API if the first one fails.
        do {
            if isZip {
                return try await backupZipSearch(
                    zip: input,
                    office: office
                )
            } else if let state {
                return try await backupStateSearch(
                    state: state,
                    office: office
                )
            }
        } catch {
            print("Backup API error: \(error)")
        }

        throw RepresentativeError.serviceUnavailable
    }

    private func originalSearch(
        input: String,
        state: String?,
        isZip: Bool,
        office: OfficeType
    ) async throws -> [Representative] {

        let path: String
        let parameter: String
        let value: String

        if isZip {
            path = "getall_mems.php"
            parameter = "zip"
            value = input
        } else {
            path = office == .senators
                ? "getall_sens_bystate.php"
                : "getall_reps_bystate.php"

            parameter = "state"
            value = state!
        }

        var components = URLComponents()
        components.scheme = "https"
        components.host = "whoismyrepresentative.com"
        components.path = "/\(path)"
        components.queryItems = [
            URLQueryItem(name: parameter, value: value),
            URLQueryItem(name: "output", value: "json")
        ]

        guard let url = components.url else {
            throw RepresentativeError.serviceUnavailable
        }

        let data = try await download(from: url)

        let response = try JSONDecoder().decode(
            RepresentativesResponse.self,
            from: data
        )

        if !isZip {
            return response.results
        }

        return response.results.filter { person in
            let isSenator = person.district
                .localizedCaseInsensitiveContains("seat")

            return office == .senators
                ? isSenator : !isSenator
        }
    }

    private func backupZipSearch(
        zip: String,
        office: OfficeType
    ) async throws -> [Representative] {

        let url = URL(
            string: "https://openamerica.io/api/zip-lookup/\(zip)/"
        )!

        let data = try await download(from: url)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let response = try decoder.decode(
            ZipResponse.self,
            from: data
        )

        let members = office == .senators
            ? response.senators
            : response.representatives

        return members.map { member in
            let website = member.detailUrl.map { path in
                path.hasPrefix("http")
                    ? path
                    : "https://openamerica.io\(path)"
            }

            return Representative(
                name: member.naturalName ?? member.name,
                state: member.state,
                district: office == .senators
                    ? "Senator" : "House member",
                phone: nil,
                office: nil,
                link: website,
                party: member.party
            )
        }
    }

    private func backupStateSearch(
        state: String,
        office: OfficeType
    ) async throws -> [Representative] {

        var components = URLComponents(
            string: "https://civdotiq.org/api/v1/representatives"
        )!

        components.queryItems = [
            URLQueryItem(name: "state", value: state),
            URLQueryItem(
                name: "chamber",
                value: office == .senators ? "senate" : "house"
            )
        ]

        guard let url = components.url else {
            throw RepresentativeError.serviceUnavailable
        }

        let data = try await download(from: url)

        guard
            let json = try JSONSerialization.jsonObject(
                with: data
            ) as? [String: Any],
            let members = json["data"] as? [[String: Any]]
        else {
            throw RepresentativeError.serviceUnavailable
        }

        return members.compactMap { member in
            guard let name = member["name"] as? String else {
                return nil
            }

            let district =
                member["district"] as? String
                ?? (member["district"] as? Int).map(String.init)
                ?? (office == .senators ? "Senator" : "House member")

            return Representative(
                name: name,
                state: member["state"] as? String ?? state,
                district: district,
                phone: member["phone"] as? String,
                office: nil,
                link: member["website"] as? String,
                party: member["party"] as? String
            )
        }
    }

    private func download(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.timeoutInterval = 10

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw RepresentativeError.serviceUnavailable
        }

        return data
    }

    private func stateCode(for input: String) -> String? {
        let states: [String: String] = [
            "ALABAMA": "AL", "ALASKA": "AK",
            "ARIZONA": "AZ", "ARKANSAS": "AR",
            "CALIFORNIA": "CA", "COLORADO": "CO",
            "CONNECTICUT": "CT", "DELAWARE": "DE",
            "FLORIDA": "FL", "GEORGIA": "GA",
            "HAWAII": "HI", "IDAHO": "ID",
            "ILLINOIS": "IL", "INDIANA": "IN",
            "IOWA": "IA", "KANSAS": "KS",
            "KENTUCKY": "KY", "LOUISIANA": "LA",
            "MAINE": "ME", "MARYLAND": "MD",
            "MASSACHUSETTS": "MA", "MICHIGAN": "MI",
            "MINNESOTA": "MN", "MISSISSIPPI": "MS",
            "MISSOURI": "MO", "MONTANA": "MT",
            "NEBRASKA": "NE", "NEVADA": "NV",
            "NEW HAMPSHIRE": "NH", "NEW JERSEY": "NJ",
            "NEW MEXICO": "NM", "NEW YORK": "NY",
            "NORTH CAROLINA": "NC", "NORTH DAKOTA": "ND",
            "OHIO": "OH", "OKLAHOMA": "OK",
            "OREGON": "OR", "PENNSYLVANIA": "PA",
            "RHODE ISLAND": "RI", "SOUTH CAROLINA": "SC",
            "SOUTH DAKOTA": "SD", "TENNESSEE": "TN",
            "TEXAS": "TX", "UTAH": "UT",
            "VERMONT": "VT", "VIRGINIA": "VA",
            "WASHINGTON": "WA", "WEST VIRGINIA": "WV",
            "WISCONSIN": "WI", "WYOMING": "WY",
            "DISTRICT OF COLUMBIA": "DC"
        ]

        if let code = states[input] {
            return code
        }

        if states.values.contains(input) {
            return input
        }

        return nil
    }
}
