import browser_cookie3
import requests
import pandas as pd
from io import StringIO
import os
import tempfile
import shutil

def get_chrome_cookies():
    # Copy the cookies file to a temporary location to bypass file lock
    appdata = os.environ.get('LOCALAPPDATA')
    cookie_path = os.path.join(appdata, r'Google\Chrome\User Data\Default\Network\Cookies')
    
    if not os.path.exists(cookie_path):
        # Try profile 1, profile 2 etc or default
        cookie_path = os.path.join(appdata, r'Google\Chrome\User Data\Profile 1\Network\Cookies')
        if not os.path.exists(cookie_path):
            print("Cookie file not found.")
            return None
            
    temp_dir = tempfile.gettempdir()
    temp_cookie_path = os.path.join(temp_dir, 'TempCookies')
    
    try:
        shutil.copy2(cookie_path, temp_cookie_path)
    except Exception as e:
        print(f"Failed to copy cookie file: {e}")
        return None

    try:
        # We need to tell browser_cookie3 to use the copied file
        cj = browser_cookie3.chrome(cookie_file=temp_cookie_path, domain_name='docs.google.com')
        return cj
    except Exception as e:
        print(f"Failed to load cookies: {e}")
        return None
    finally:
        try:
            os.remove(temp_cookie_path)
        except:
            pass

def test_cookie():
    url = "https://docs.google.com/spreadsheets/d/1iafhb3TOIXiUBUk2I48dmqaWYzlOEl53t9SmsSu1CC4/export?format=csv&gid=934210547"
    cj = get_chrome_cookies()
    if not cj:
        print("Could not get cookies.")
        return
        
    try:
        r = requests.get(url, cookies=cj)
        if r.status_code == 200:
            df = pd.read_csv(StringIO(r.text))
            print("Successfully fetched data!")
            print(df.head())
        else:
            print(f"Failed with status: {r.status_code}")
            print(r.text[:500])
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    test_cookie()
