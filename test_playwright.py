from playwright.sync_api import sync_playwright
import pandas as pd
from io import StringIO
import os
import time

def fetch_spreadsheet_data():
    appdata = os.environ.get('LOCALAPPDATA')
    user_data_dir = os.path.join(appdata, 'Google', 'Chrome', 'User Data_ObsidianBot')
    
    url = "https://docs.google.com/spreadsheets/d/1iafhb3TOIXiUBUk2I48dmqaWYzlOEl53t9SmsSu1CC4/export?format=csv&gid=934210547"
    
    print("Launching browser...")
    with sync_playwright() as p:
        browser = p.chromium.launch_persistent_context(
            user_data_dir=user_data_dir,
            headless=False, # We keep it visible so user can login if needed
            channel="chrome"
        )
        page = browser.new_page()
        print(f"Navigating to {url} ...")
        
        # Go to the Google Sheet CSV export URL
        response = page.goto(url)
        
        # If it redirects to accounts.google.com, we need to wait for login
        if "accounts.google.com" in page.url:
            print("Please log in to your Google Account in the opened browser window.")
            print("Waiting for login to complete...")
            # Wait until the URL changes back to docs.google.com or similar
            page.wait_for_url("**/export?format=csv*", timeout=300000) # 5 minutes wait
            print("Login successful! Proceeding...")
            # Navigate again to get the actual download
            response = page.goto(url)
        
        # Try to read the content. Wait, if it's a download, goto() might not return text, it might trigger a download.
        # Let's intercept the download.
        print("Fetching data...")
        content = ""
        try:
            # When format=csv is used, it usually just downloads a file.
            # We can read the response body if it's rendered as text, but typically it's an attachment.
            # Playwright handles downloads differently.
            pass
        except Exception as e:
            pass

def test_playwright_download():
    appdata = os.environ.get('LOCALAPPDATA')
    user_data_dir = os.path.join(appdata, 'Google', 'Chrome', 'User Data_ObsidianBot')
    
    url = "https://docs.google.com/spreadsheets/d/1iafhb3TOIXiUBUk2I48dmqaWYzlOEl53t9SmsSu1CC4/export?format=csv&gid=934210547"
    
    with sync_playwright() as p:
        browser = p.chromium.launch_persistent_context(
            user_data_dir=user_data_dir,
            headless=False,
            channel="chrome",
            accept_downloads=True
        )
        page = browser.new_page()
        
        if "accounts.google.com" in page.goto("https://docs.google.com/spreadsheets/d/1iafhb3TOIXiUBUk2I48dmqaWYzlOEl53t9SmsSu1CC4/edit").url:
            print("Please log in to your Google Account. Waiting...")
            page.wait_for_url("**/spreadsheets/**", timeout=300000)
            print("Logged in!")
            
        print("Downloading CSV...")
        with page.expect_download() as download_info:
            page.goto(url)
        download = download_info.value
        path = download.path()
        
        df = pd.read_csv(path)
        print("Data fetched successfully!")
        print(df.head())
        
        browser.close()

if __name__ == "__main__":
    test_playwright_download()
