"""Sends the parts of the Google Play listing fastlane supply does not carry.

  python3 tool/store_listing/play_details.py <service-account.json> [--dry-run]

From fastlane/play/:
  details.json     contact email, website and default language
  data_safety.csv  the Data safety answers, in Google's own CSV template

Category, privacy policy URL, content rating, target audience, ads, app access
and financial features have no API: those stay in the Play Console.
"""

import argparse
import json
import pathlib
import sys

from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account

PACKAGE = "io.github.kodsama.fireraccoon"
API = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}"
PLAY = pathlib.Path(__file__).resolve().parents[2] / "fastlane" / "play"


def check(response):
    if not response.ok:
        sys.exit(f"{response.request.method} {response.url}: {response.status_code} {response.text}")
    return response.json() if response.content else {}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("key", help="service account JSON key")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="validate the details edit without committing it; Data safety has no dry run, so it is skipped",
    )
    args = parser.parse_args()

    credentials = service_account.Credentials.from_service_account_file(
        args.key, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    session = AuthorizedSession(credentials)

    details = json.loads((PLAY / "details.json").read_text())
    edit = check(session.post(f"{API}/edits"))["id"]
    check(session.put(f"{API}/edits/{edit}/details", json=details))
    if args.dry_run:
        check(session.post(f"{API}/edits/{edit}:validate"))
        session.delete(f"{API}/edits/{edit}")
        print("details: valid, not committed")
        return
    check(session.post(f"{API}/edits/{edit}:commit"))
    print("details: committed")

    labels = (PLAY / "data_safety.csv").read_text()
    check(session.post(f"{API}/dataSafety", json={"safetyLabels": labels}))
    print("data safety: sent")


if __name__ == "__main__":
    main()
