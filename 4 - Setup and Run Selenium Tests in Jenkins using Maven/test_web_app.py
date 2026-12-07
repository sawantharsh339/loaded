import os
import pytest
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By

# Read configuration from environment variables with safe defaults for local and CI/CD runs
APP_URL = os.environ.get("APP_URL", "http://localhost:8081")
EXPECTED_TITLE = os.environ.get("EXPECTED_TITLE", "Portfolio")


@pytest.fixture
def driver():
    """Initializes and manages a headless Google Chrome browser instance for automated CI/CD testing."""
    options = Options()
    # Execute browser in headless mode without a graphical display window (mandatory for background Jenkins services)
    options.add_argument("--headless=new")
    # Security flag for containerized and unprivileged sandbox execution
    options.add_argument("--no-sandbox")
    # Overcome limited shared memory space in server environments
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
    # Standard desktop viewport resolution
    options.add_argument("--window-size=1920,1080")

    # Selenium 4.6+ automatically discovers and downloads the matching ChromeDriver via Selenium Manager
    browser = webdriver.Chrome(options=options)
    browser.implicitly_wait(5)
    yield browser
    browser.quit()


def test_page_has_title(driver):
    """Test Case 1: Verifies that the deployed web application loads and serves a non-empty HTML <title> tag."""
    driver.get(APP_URL)
    assert driver.title.strip() != "", f"Verification Failed: Title at {APP_URL} is empty or page unreachable."


def test_page_title_matches_expected(driver):
    """Test Case 2: Verifies that the page title contains the expected branding/student identification string."""
    assert EXPECTED_TITLE.strip() != "", "EXPECTED_TITLE environment variable must not be empty."
    driver.get(APP_URL)
    assert EXPECTED_TITLE.lower() in driver.title.lower(), (
        f"Verification Failed: Expected '{EXPECTED_TITLE}' not found inside page title '{driver.title}'"
    )


def test_page_has_content(driver):
    """Test Case 3: Verifies that the page body contains rendered textual content and does not serve a blank page."""
    driver.get(APP_URL)
    body = driver.find_element(By.TAG_NAME, "body")
    assert len(body.text.strip()) > 0, f"Verification Failed: Page body at {APP_URL} contains no readable text."
