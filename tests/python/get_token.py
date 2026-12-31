from os import environ, wait
from secrets import choice
import warnings

from pyotp import totp
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.wait import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException
from pyotp.totp import TOTP

options = webdriver.ChromeOptions()
options.add_argument("--headless=new")
options.add_argument("--window-size=1920,1080")
options.add_argument("--no-sandbox")
options.add_argument("--disable-dev-shm-usage")
chrome = webdriver.Chrome(options=options)
for name in ("loopback-network", "clipboard-read", "clipboard-write"):
    chrome.execute_cdp_cmd(
        "Browser.setPermission",
        {
            "origin": "https://www.boot.dev",
            "permission": {"name": name},
            "setting": "granted",
        },
    )
chrome.get("https://boot.dev/")
warnings.simplefilter("ignore")


def set_input(name, value):
    input = WebDriverWait(chrome, 5).until(
        EC.visibility_of_element_located((By.NAME, name))
    )
    input.send_keys(value)


def click_sign_in_button():
    elem = chrome.find_element(By.XPATH, "//span[text()='Sign In & Skip Demo →']")
    elem.click()


def submit_form():
    WebDriverWait(chrome, 5).until(
        EC.element_to_be_clickable((By.NAME, "commit"))
    ).click()


def get_token():
    totp = TOTP(environ["BOOTDEV_OTP"])
    set_input("app_otp", totp.now())


def authorize():
    try:
        elem = WebDriverWait(chrome, 5).until(
            EC.element_to_be_clickable((By.NAME, "authorize"))
        )
    except TimeoutException:
        return
    elem.click()


def github_login():
    elem = WebDriverWait(chrome, 5).until(
        EC.visibility_of_element_located(
            (By.XPATH, "//span[text()='Sign in with GitHub']")
        )
    )
    elem.click()
    set_input("login", environ["BOOTDEV_USERNAME"])
    set_input("password", environ["BOOTDEV_PASSWORD"])
    submit_form()
    get_token()
    authorize()


def get_code():
    chrome.get("https://boot.dev/cli/login")
    elem = WebDriverWait(chrome, 15).until(
        EC.visibility_of_element_located(
            (By.XPATH, "//button[@aria-label='Copy to clipboard']")
        )
    )
    sibling = elem.find_element(By.XPATH, "preceding-sibling::*[1]")
    return sibling.get_attribute("textContent")


def main():
    click_sign_in_button()
    github_login()
    environ["BOOTDEV_OTP_CODE"] = get_code()
    print(get_code())


if __name__ == "__main__":
    main()
