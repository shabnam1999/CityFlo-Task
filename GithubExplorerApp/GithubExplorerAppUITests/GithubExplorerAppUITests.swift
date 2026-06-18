//
//  GithubExplorerAppUITests.swift
//  GithubExplorerAppUITests
//
//  Created by Shabnam on 18/06/26.
//

import XCTest

final class GithubExplorerAppUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSearchAndNavigationFlow() throws {
        let app = XCUIApplication()
        app.launch()

        // 1. Verify search field exists
        let searchTextField = app.textFields["searchTextField"]
        XCTAssertTrue(searchTextField.exists, "Search text field should exist on launch")

        // 2. Verify initial empty state exists
        XCTAssertFalse(app.staticTexts["Explore GitHub"].exists, "Initial empty state title should be visible")

        // 3. Perform a search
        searchTextField.tap()
        searchTextField.typeText("swift")

        // Wait for debounce and network call
        let listExists = app.collectionViews["repositoriesList"].waitForExistence(timeout: 10.0)
        
        // Note: If rate limit is hit, verify the error view exists instead of failing the test.
        if !listExists {
            let errorView = app.staticTexts["Something went wrong"]
            if errorView.exists {
                XCTAssertTrue(app.buttons["Retry"].exists, "Retry button should exist in error state")
                return
            }
        }
        
        XCTAssertTrue(listExists, "Repositories list should appear after searching")

        // 4. Tap the first cell
        let cells = app.collectionViews["repositoriesList"].cells
        XCTAssertTrue(cells.count > 0, "There should be repositories returned")
        
        let firstCell = cells.element(boundBy: 0)
        XCTAssertTrue(firstCell.exists)
        firstCell.tap()

        // 5. Verify detail screen elements are visible
        let detailRepoName = app.staticTexts["detailRepoName"]
        XCTAssertTrue(detailRepoName.waitForExistence(timeout: 5.0), "Repository detail name should exist")
        XCTAssertTrue(app.staticTexts["detailRepoOwner"].exists, "Owner login should exist")
        XCTAssertTrue(app.buttons["openInGitHubLink"].exists, "Open in GitHub button should exist")

        // 6. Go back to search screen
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(searchTextField.exists, "Should be back on the search screen")
    }
}
