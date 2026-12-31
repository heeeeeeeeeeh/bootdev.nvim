import time
import warnings
from os import environ, wait
from secrets import choice

from pyotp import totp
from pyotp.totp import TOTP
from selenium import webdriver
from selenium.common.exceptions import TimeoutException, NoSuchElementException
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.wait import WebDriverWait

MAX_TRIES = 4
RETRY_COOLDOWN = 5
options = webdriver.ChromeOptions()
options.page_load_strategy = "eager"
if not environ.get("DISPLAY", None) and not environ.get("WAYLAND_DISPLAY"):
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


def check_code_used():
    try:
        WebDriverWait(chrome, 5).until(
            EC.visibility_of_element_located(
                (
                    By.XPATH,
                    "//div[contains(concat(' ', normalize-space(@class), ' '), ' js-flash-alert ')] [contains(., 'two-factor code you entered has already been used')]",
                )
            )
        )
    except TimeoutException:
        return
    raise Exception("otp code already used")


def get_token():
    totp = TOTP(environ["BOOTDEV_OTP"])
    set_input("app_otp", totp.now())
    check_code_used()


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


def check_loggedin():
    try:
        chrome.find_element(
            By.XPATH, "//p[text()='You are not logged in, please do so to get a code.']"
        )
    except NoSuchElementException:
        return
    raise Exception("Not loggedin")


def get_code():
    chrome.get("https://boot.dev/cli/login")
    check_loggedin()
    elem = WebDriverWait(chrome, 15).until(
        EC.visibility_of_element_located(
            (By.XPATH, "//button[@aria-label='Copy to clipboard']")
        )
    )
    sibling = elem.find_element(By.XPATH, "preceding-sibling::*[1]")
    return sibling.get_attribute("textContent")


def main():
    loggedin = False
    try:
        chrome.get("https://boot.dev/")
    except TimeoutException:
        loggedin = True
    if not loggedin:
        click_sign_in_button()
        github_login()
    environ["BOOTDEV_OTP_CODE"] = get_code()
    print(get_code())


if __name__ == "__main__":
    for _ in range(MAX_TRIES):
        try:
            main()
            break
        except Exception as e:
            print(e)
            time.sleep(RETRY_COOLDOWN)
