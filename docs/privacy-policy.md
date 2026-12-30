# FireRaccoon privacy policy

Effective 30 December 2026.

FireRaccoon is an open source app for Firefly III, a personal finance manager
you run on a server of your own. This policy covers the FireRaccoon apps for
Android, iOS, desktop and the web, and the FireRaccoon server you can run in
Docker.

## The short version

FireRaccoon has no servers of its own. It does not collect, sell or share your
data, shows no ads and contains no analytics or crash reporting. Your financial
data travels only between your device and the Firefly III server you connect
it to.

## What the app handles, and where it goes

**Your Firefly III data.** Accounts, transactions, budgets, bills, piggy banks
and the other records you keep in Firefly III are read from and written to the
Firefly III server whose address you enter. FireRaccoon holds them in memory
while it runs; the only part kept on your device is the undo history, a list of
your own recent changes so they can be reversed. For something you delete, that
includes what is needed to bring it back, such as an account's transactions and
the files attached to them. Nothing of it is sent anywhere else.

**Your Firefly III credentials.** The address of your server and the personal
access token or OAuth sign-in you give FireRaccoon are kept on your device in
the platform's secure storage (Android Keystore, Apple Keychain, or the
equivalent on desktop). They are sent only to that server.

**Settings and people.** Theme, language, the people in your household, which
accounts belong to whom and similar preferences are kept on your device. Some
of them are also stored as preferences in your own Firefly III server so your
other devices see the same ones.

**Passwords for people in FireRaccoon.** If you protect a person with a
password, FireRaccoon keeps only a salted hash of it on your device. When you
choose a new password, the app can check whether it appears in known data
breaches using the Have I Been Pwned "range" service: it sends only the first
five characters of the password's SHA-1 hash to `api.pwnedpasswords.com`, never
the password itself, and that service cannot tell which password was checked.

**Fingerprint and face unlock.** Biometric unlock uses your device's own
biometric system, or in a browser a passkey the browser keeps for you.
FireRaccoon never sees or stores biometric data; it only learns whether the
check passed.

**Backups.** Backups you take are written to your device, or to the backups
folder of a FireRaccoon server you run, and can be sealed with a password. They
are not uploaded anywhere by FireRaccoon. On Android the app keeps its data out of
Google's cloud backup.

**Profile photos.** On a phone you pick one with the system's photo picker, so
FireRaccoon sees only the photo you choose. It stays on your device, or on the
FireRaccoon server you run.

**Bank statements.** A statement file you import is read on your device to
match its rows against Firefly III. The matched transactions are written to
your Firefly III server; the file itself is not sent anywhere.

## The FireRaccoon server

If you run FireRaccoon in Docker, its data (users, settings, agent keys,
backups) lives in an encrypted volume on your machine. You control that
machine, its logs and who can reach it.

## Children

FireRaccoon is meant for adults managing their own money and is not directed
at children.

## Your choices

Because your data lives on your own server and device, you are in full
control: delete transactions in Firefly III, sign out in FireRaccoon's
settings to remove the stored credentials, or uninstall the app to remove its
local data.

## Changes

Changes to this policy are published at this address, and its history is in
the FireRaccoon repository on GitHub.

## Contact

Questions about this policy: open an issue at
https://github.com/kodsama/FireRaccoon/issues.
