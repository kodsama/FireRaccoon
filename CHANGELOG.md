# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- With "Require login" on, FireRaccoon locks itself after 15 minutes without use,
  on every platform.
- A FireRaccoon server answers agents itself at `/mcp`, so people who only use it
  in a browser can connect one too. Settings under MCP shows the address.
- Server: only an admin or whoever took a backup can delete it or write over it.
- French, Portuguese and Swedish had some 250 texts in English, the subscription,
  piggy bank and transaction forms among them, and every language about 100 more.
  All are translated.
- Amounts are shown with the decimals their currency has: none for yen, up to
  eight for bitcoin.
- Undoing the deletion of an account or payee brings back its transactions,
  repeating transactions, piggy bank savings and files, not only its name.
  Deleting a payee, or an account from its edit window, can be undone at all.
- Undoing the deletion of a transaction brings back the files on it.
- Backups hold the files attached to transactions, accounts, budgets and the
  rest, and a restore puts them back. Restoring a changed split transaction also
  dropped the files on its lines, and no longer does.
- A new password ends that person's agent keys, which the old one could have
  been used to read. Create new ones after changing it.
- The Android and iOS apps run the MCP server too, on localhost like the
  desktop apps, so an agent on the same device can connect with an agent key
  from Settings. On iOS it runs while the app is on screen.
- Firefly backups work in a web build with no server behind it. They are kept
  in the browser and can be downloaded.
- Biometric unlock works in a browser, through a passkey, and on Linux, with a
  finger enrolled in the desktop's settings.
- OAuth sign-in works in a browser when FireRaccoon and Firefly III share an
  origin.
- Account details (bank check, currency effect, investment value and holdings,
  home equity) open on phones and narrow windows, not only on wide ones.
- On phones: hiding and reordering the menu in Settings applies to More, which
  also shows connection status and net worth. Transactions show their date, the
  home card shows the savings line, and a tap on a cash flow month shows its
  figures.
- A profile photo can come from the photo library on iOS and Android.
- With no language picked in the app, it follows the system language, including
  the per-app setting on iOS, macOS and Android.
- Table columns can be moved and resized with the keyboard or a screen reader:
  focus a heading, then Left and Right, with Shift to resize.

### Changed

- An open app asks Firefly every five minutes whether anything changed, and
  reads everything again only then.
- Server: the web app is sent compressed and Firefly answers are streamed, so
  pages open faster.
- Checking a protected backup, the money flow chart, long repeating payments,
  statement imports and reconciling many rows are much faster, and the dashboard
  no longer downloads the whole ledger to count uncategorised transactions.
- The splash screen on phones shows the raccoon, bigger, on the app's own
  background. Android 12 and later no longer put a white circle behind it.
- History has one export button. It opens a save dialog on a desktop, the
  share sheet on a phone, and downloads in a browser.
- The dashboard, forecasts, categories and the change history do less work on a
  large ledger.

### Fixed

- Totals, charts and forecasts added money in different currencies together one to
  one. Everything is converted to the primary currency first, at the amount or
  rate Firefly III holds. Money it has no rate for is left out and named, on the
  dashboard and in what agents are told.
- The currency effect on an account was empty on recent Firefly III versions, and
  a rate was found only for the exact days one was stored.
- A payout from a loan into an account in another currency was counted at the
  loan's amount.
- Moving a table column moved another one when columns were hidden, and nothing
  could be moved to the last place.
- Settings said nothing when the Cosmos sign-in window could not open.
- A tap beside a form threw away everything typed into it.
- More showed zeros where a list had not loaded, "and N more" was English in every
  language, and several icon buttons had no name for a screen reader.
- MCP: copying or editing a split transaction dropped new accounts and currency and
  said done. What cannot be applied is refused, as are splits that do not add up
  to the amount and arguments of the wrong kind.
- MCP: `store_reconciliation` sent twice wrote a second correction and payback.
- MCP: figures and balances that reach back over a year were read from the last
  year only, `end_date` alone gave nothing for older dates, and the day a clock
  changes was left out. `get_budget_limits` also returned the next month.
- MCP: a change that got no answer says it may have been stored, a restore that
  failed partly says so, and rewriting future rows keeps their notes.
- Backups hold the corrections a reconciliation wrote, and restoring from one that
  does not leaves them alone. Credit cards could not be created or restored,
  because Firefly asks for a payment date that was not sent.
- Budget suggestions left out what was spent on the last day of each month.
- Budgets on the dashboard always showed nothing spent.
- Forecasts counted only the first line of a split payment, took two equal
  payments on one day for one, ignored "skip" on subscriptions and on rules such
  as every other second Monday, and added a transfer to an account in another
  currency at the amount sent rather than the one received.
- A deposit paid in another currency was counted at the foreign amount.
- The monthly review and the debt plan read a split transaction as its first line,
  and month-end balances took off transactions that lie ahead.
- Server: undo history is kept for each person. It was shared, so one person could
  undo what another had done, and an agent key could write over it. A history too
  long for the server loses its oldest entries instead of not being saved.
- Server: somebody sending a sign-in slowly, or many behind one proxy, could keep
  everybody else from signing in.
- The example compose files shipped a storage password the server refuses, so a
  first start never came up. It is empty now, and the app asks for one.
- Six texts about people and signing in were still in English in every other
  language, and out of date. In Chinese, the forecast did not say its margin or
  the date an account runs short.
- A typed `1,000` was saved as 1, and `1.500` as 1.5. An amount that can be read two ways is now
  refused, and `1,234.56` and `1.234,56` are both understood.
- Undo could lose what it was meant to keep: a history that failed to load was
  written over by the next change, and an undo without a connection counted as
  done. The first is kept aside, the second is refused.
- Deleting something whose files or transactions are too much for the history
  to keep asks first and names them. It used to say it could be undone.
- Trying again after an account came back only partly could add transactions or
  the account itself a second time.
- What household members owe each other forgot everything older than a year, and
  counted other currencies as if they were the household's.
- A connection the device refused to store was reported as saved, and was gone
  at the next start.
- Backups put files on repeating transactions back, and no longer leave out a
  file that takes more than 45 seconds to download.
- Agents: transactions filtered by reconciled status left out everything older
  than a year without saying so.
- A person's form stayed on saving when the server did not answer, and errors
  still came up in English or with technical wording in front.
- Releases were published with files missing. One now stays a draft until every
  package is there. The `.rpm` is part of it for the first time.
- Undoing an edit, a reconcile or a delete of a split transaction turned it into
  one line. Every line now comes back.
- Saving a split transaction from a list that showed only some of its lines
  deleted the others in Firefly. Lines the edit does not mention now stay as
  they are, in the app, in undo, in tag merges and through MCP.
- Editing a split replaced every one of its lines with a new one, which lost
  their attachments and links.
- Emptying a note, category, budget, subscription or tags said saved and changed
  nothing.
- Taking the banking-day rule off a repeating transaction said saved, but the
  rule stayed and went on deciding the date. The same went for emptied notes on
  budgets, savings goals, categories and payees, a tag's description, a savings
  goal's target date and a subscription's group. All are emptied now, in the
  app, in undo, in a restore and through MCP.
- Where Firefly has no way to empty a field, the app says so instead of saying
  saved: a subscription's notes and end dates, a savings goal's group, and a
  budget's repeating amount.
- Editing a category, tag or payee showed an empty note when there was one.
- Backups left out category notes and tag descriptions.
- Transactions, budgets, subscriptions, piggy banks, recurring transactions,
  liabilities and accounts did not take a decimal comma, which is the only
  separator a phone set to Swedish, French or Portuguese offers. A liability was
  created without its amount, and an account kept its old balance, with nothing
  said.
- A phone's number pad had no minus for an account's opening and virtual balance.
- Amounts were cut to two decimals on their way to Firefly III. Editing the
  category of a bitcoin or Kuwaiti dinar transaction also changed its amount,
  and so did any save of a piggy bank, budget, subscription, repeating
  transaction, liability or account balance in such a currency. They keep every
  decimal the currency has, in the app, over MCP and in the CSV export.
- Undoing the delete of a transaction, or restoring one from a backup, brought it
  back without what an import or another app had put on it: internal reference,
  external id and link, SEPA fields, location, link to its recurring transaction,
  and book, process, due, payment and invoice dates. A backup also left out the
  interest date. Backups taken from now on hold all of these.
- Deleting an account or a payee deletes every transaction it has in Firefly III.
  The app did not say so, and for a payee it read as if only the name would go.
  The question now says what is deleted, and the lists are read again after.
- Undoing the creation of an account deleted it together with anything an import
  or an agent had put on it since. That undo is refused while the account holds
  transactions.
- An interest date can be taken off a transaction again, and undoing the change
  that set one removes it.
- The transaction form kept spinning when the accounts could not be loaded, and
  stayed silent when the categories, budgets or subscriptions could not.
- The search box took back a trailing space, so a second word stuck to the
  first, and could drop letters typed while a page was loading.
- The full name, share and amount of a slice in the statistics ring needed a
  mouse. Holding a finger on the slice now shows them.
- The connection was checked every two minutes while the app was hidden, and the
  status shown on return could be as old.
- One message with a field of the wrong type ended a standalone MCP server.
- `tool/firefly_backup.sh` copied the database while it was being written, which
  can give a backup that does not open, and a restore emptied the volumes before
  finding out that the archive was damaged. Its archives are now readable by
  their owner only.
- A name Firefly refused for any reason was reported as already in use.
- Linking a payee to a category, tag or budget skipped split transactions.
- Linking a payee, category or tag kept only the first line of a repeating
  transaction and deleted the others in Firefly.
- A second tap on undo while the first was still running took the change back
  twice. An undo Firefly refuses now says why instead of doing nothing.
- Undo stopped working on a row that had been deleted and brought back, because
  older entries still named the old one.
- Reverting an older change also took back everything done to that row since.
- A change made while an undo was running was missing from the history.
- A split transaction that Firefly returned across two pages lost lines and
  showed the wrong total.
- Forecasts dropped every later payment after a clock change, and repeating
  payments could shift by a day or a week.
- Budgets past Firefly's first page were missing, also from backups.
- MCP: `store_reconciliation` accepted transactions of another account and
  counted one named twice, both of which wrote a wrong correction.
- MCP: `get_transactions` for a single day also returned the next one.
- MCP: `delete_backups` stopped at the first id it could not read.
- A saved withdrawal moved the balance of every account in the sidebar until the
  next refresh.
- A server that stopped answering left the app waiting for good. Calls now give
  up after a minute, and the server after two when Firefly hangs.
- Amounts showed a euro sign until the ledger's own currency was read.
- Restoring a backup could change or delete the wrong row when a recreated
  account, category or budget shared its number with something else. It also left
  the old amount on reconciled transactions, brought piggy banks back empty, put
  automatic budgets in the ledger's main currency, and failed on repeating
  payments due after the 10th.
- Pausing a repeating transaction with several lines deleted all but the first,
  and undoing an edit of one did the same. Undoing its deletion did nothing.
- Importing a statement wrote a line that looked like a past transfer as a
  withdrawal, and left out the fee Revolut charges on top of an amount.
- MCP: `update_recurrence` dropped every schedule after the first,
  `update_budget_limit` moved a limit to the ledger's main currency,
  `update_budget` turned an automatic budget asked off into another kind, and
  `update_piggy_bank` accepted a currency it could not change. Dates that do not
  exist are refused instead of rolling into the next month.
- Leaving a page or closing a form while it saved or deleted lost the undo entry.
- An open subscription, or an extra payment tried on a debt, jumped to another
  entry when the list changed.
- A budget whose transactions could not be read said it had none.
- Undoing a change of the page size did nothing.
- On a server, any failed sign-in said the password was wrong.
- On a server, a member who changed their own password was told it worked while
  the server had refused it. Members can now change their password and
  preferences themselves.
- On a server, Settings showed switches for requiring a login and for
  fingerprints that did nothing there.
- The budget year view shows each budget's total on phones too.
- The forecast's lowest point could miss the day it fell on.
- A credit card payback that failed halfway showed rows as open that Firefly had
  already reconciled.
- Leaving Transactions while rows were being reconciled lost their undo entries.
- Links to a search on payees, categories, piggy banks and subscriptions opened
  the page without the search.
- The connection test could hang, and called a Firefly server error a wrong
  address.
- A crash or a full disk while saving the change history could lose all of it.
- Recurring payments written ahead could be created twice.
- Balances and card payment figures went stale after an undo or an edit.
- A password protected backup is refused when one of its files is not.
- The installed web app was locked to portrait.
- Sharing an export on a phone reported success after a cancel.
- Transactions in Chinese showed a placeholder instead of category and date.
- On iOS, importing settings, a bank statement or holdings and picking a
  profile photo did nothing: the file picker was refused before it opened.
- On Android, OAuth sign-in never came back to the app.
- "Back up Firefly data" and the history export reported a file that a phone
  never shows and a browser never wrote. Both now go where the person chooses.
- On Windows and Linux, the OAuth sign-in window started a second copy of
  FireRaccoon in its title bar, MCP server included. The Cosmos window on Linux
  did the same.
- A biometric unlock that cannot be turned on says so instead of leaving the
  switch where it was.
- Server: saves that arrived together could corrupt the encrypted state file,
  after which the server no longer started. They now queue, and each one
  replaces the file in a single step.
- Server: a restart or a dropped connection no longer signs everyone out.
- Windows: the `.msi` installed only the program file, so the app could not
  start, and a newer `.msi` did not replace an older one.
- A locked keychain at startup could wipe everyone's FireRaccoon password.
- The Docker examples and deployment guide pointed at port 80. The container
  listens on 8080, and serves its own `/api`, which the guide sent to Firefly.

### Security

- A copied agent key leaves the clipboard after two minutes, unless something else
  was copied since. Android hides it in the copy preview, iOS and macOS clear it
  themselves. Not in a browser, which does not let a page do that.
- Android 12 and older no longer show balances in the list of recent apps. That
  also blocks screenshots there. Android 13 and later still allow them.
- Server: a slash written as `%2F` could get a request past the rule on which
  paths a person may use. Seven settings routes no app has called are gone.
- Server: creating the encrypted store from the browser now takes the setup code
  the server prints in its log. Before, whoever reached a new server first could
  choose its password and become its admin. A new store is refused while
  `DATA_PASSWORD` is still the `CHANGE_ME` of the examples. Existing stores open
  as before.
- When the keychain could not be read, everybody looked like having no password
  and could be picked from the list. The app now stays locked and says why.
- Server: only an admin can read Firefly's users, webhooks and configuration
  through it. An agent key can no longer change the household's settings or
  profile pictures.
- Server: one caller is limited to 30 wrong passwords whatever the names, a body
  sent along with a read is ignored, and old sessions and revoked agent keys no
  longer pile up. Behind a proxy the limit needs `TRUSTED_PROXIES`, and the
  server warns in its log while that is missing.
- Server: a new store costs as much to guess as a sign-in password, files in
  `DATA_DIR` are readable by the server alone, and the web files are read-only.
- Agents: `delete_account` changes nothing until it is called with `confirm`,
  and says first how many transactions would go.
- The list of recent apps shows no balances any more, on iOS and on Android 13
  and later.
- Signing out while the server did not answer left the app sending the old
  session with every later call.
- Server: "Log out" and "Switch user" did not end the session, so whoever opened
  the app next was still signed in.
- Server: another site on the same host could send changes with a signed-in
  browser's cookie. The cookie now only reads; changes need the session itself.
- Server: an encoded path could reach parts of Firefly's API that are closed off.
- Server: the time a failed sign-in took told which names exist.
- Server: two people setting up the same new server at once could leave it with a
  storage password neither of them knew.
- Password hashes made by older versions are strengthened at the next sign-in.
- Server: a very long password no longer costs minutes of processor time, which
  let anyone who could reach the sign-in page keep everyone else out.
- Server: behind a reverse proxy, anyone could lock a member out by guessing
  their password. Set `TRUSTED_PROXIES` to count wrong guesses per caller.
- Server: only the ledger part of Firefly's API can be written through
  FireRaccoon. Its users, configuration, webhooks and data removal cannot.
- Server: a person can hold 50 agent keys, with labels up to 200 characters.
- OAuth sign-in checks that the answer belongs to the sign-in it started, and
  refuses plain http outside the home network before the browser opens.
- Nothing is written to Firefly before the app knows who is signed in. Recurring
  payments written ahead could run at launch for a viewer.
- Settings backup: the passphrase now covers the server address, people and
  roles, not only the token. Someone who could edit the file could make an
  import send the Firefly token to their own server. Backups from older
  versions show the address and ask first.
- Settings exported by anyone but an admin no longer contain the Firefly token
  or password hashes.
- A viewer could restore or delete backups, import statements and use undo and
  redo when the app talked to Firefly directly. Those writes are now refused on
  every platform, as the server already did.
- Only its owner can read an agent key, and only its owner or an admin can end
  one. An agent key can no longer end others.
- Server: sessions end after 30 days without use and when a password changes,
  and the cookie is `Secure` behind https. Request size and the number of
  password checks at once are limited, and the web app may load scripts from
  its own server only.
- Server: with the Firefly address empty, people and settings could be read
  without signing in.
- MCP server: a program on the same machine could fill its memory without a key.
- Android keeps the app's data out of Google's cloud backup.
- Disconnecting also forgets the Cosmos sign-in, and the Cosmos window shows the
  address of the page asking for a password.
- The demo `compose.yml` publishes Firefly on this machine only.


## [0.22.0] - 2026-12-17

### Added

- The dashboard warns when an account will run below zero before money comes
  back in: "Top up Everyday account with 9,200 before 30 Dec", with the
  payments that take it under and the income it waits on.
  `get_cash_forecast` gives agents the same day-by-day balances, and
  `get_attention_items` carries the warning as a `top_up` note.
- Recurring payments and bills are forecast at what they last drew, not the
  amount stored on the rule, which drifts as prices change.
- Google Play: the store listing in six languages, screenshots rendered from
  the app, a privacy policy, release signing with an upload key, and CI that
  uploads each release and keeps the listing in step with the repository.
  See docs/play-store.md.

### Fixed

- With two people set up, the dashboard showed the other person's recent
  transactions, and periods of a year or longer added their income and
  spending in.
- Viewing someone else's dashboard used the signed-in person's main accounts,
  so their Everyday account, safe-to-spend and picks were the wrong person's.
- With no main account picked, the Everyday account is the one income lands
  on and bills leave, not the busiest, which could be a prepaid card.
- Safe to spend added balances in other currencies as if they were the
  primary one, counted joint accounts in full for each owner, and counted
  Sparkonto, ISK and fund accounts as spendable. `get_dashboard_kpis` now
  counts the same way and returns `everyday_balance`.

## [0.21.0] - 2026-12-10

### Added

- The month review links out: an unusual spend opens that payee's
  transactions for the month, and budgets and net worth open their pages on
  the reviewed month.

## [0.20.0] - 2026-12-10

### Added

- A budget's month bars can be picked: the transaction list below shows that
  month, and a chip naming it goes back to the period.
- Ahead says under its title what the forecast counts and leaves out, with a
  link to the switches.

### Changed

- Saved versus market on Wealth is now "What moved your net worth": every
  month as two bars from a zero line, what was kept from income and what the
  market moved. Picking a month spells out its start, end and both parts.
- A budget's average line no longer counts months above the average, which
  read as the header's count of months over the limit.

### Fixed

- On Ahead, leaving credit cards out also dropped every loan and debt
  repayment, and the Liabilities switch did nothing. Each switch now covers
  its own accounts, and Liabilities reads "Loans and debts".

## [0.19.0] - 2026-12-09

### Added

- The app reloads Firefly data on its own: after an agent writes through the
  MCP server, when the app comes back to the front, and every five minutes
  while it is in front. A budget changed elsewhere no longer keeps its old
  value on screen.
- The tidy-up banner counts uncategorised transactions across the whole
  ledger and names the selected period's share, as in "12 transactions need a
  category, 1 in 2026." Sort them now opens exactly those, with a chip to
  narrow them to the period. `get_attention_items` counts the same way and
  takes an optional period.
- A budget's month chart marks the average spend and how many months ran
  above it.

### Changed

- Every chart of amounts includes zero in its scale, so it is clear what the
  line is measured from: sparklines, Predicted balances, the projection fan
  and long-term scenarios.
- Safe to spend is the lower of what the everyday accounts hold until the
  next income, less jars and bills, and what average income leaves after the
  fixed costs ahead. Savings and jar money no longer count, and a line says
  when spending runs ahead of income. `get_dashboard_kpis` returns it.
- Budgets shows one loading state until the period's figures arrive, rather
  than reading every budget as on track and then changing.

### Fixed

- A yearly budget showed the same spend in every month and read as over in
  all of them. Each month now shows its own spend against its share of the
  limit, and a yearly budget is judged on the year.
- The Android release build failed in lint on a plugin, so releases since
  0.16.2 shipped without an APK or AAB.

## [0.18.0] - 2026-12-09

### Added

- The MCP server reads what the app shows. `get_attention_items` gives the
  dashboard's uncategorised count with the transaction ids behind it, and its
  raccoon notes. `get_liabilities` gives each loan and card's owed, borrowed,
  paid back, progress and payoff plan, with the debt-free plan across them.
  `get_month_review` gives one month's review checklist. The app and these
  reads compute each from the same engine code.
- `find_incomplete_transactions` checks withdrawals and deposits by default, as
  the dashboard banner does, takes a `types` filter for transfers too, and
  reports the period it covered.
- Charts that cross zero draw a dashed line at zero: the 90-day outlook,
  Predicted balances, the projection fan, stats over time and long-term
  scenarios. A chart that stays above or below zero draws none.

### Changed

- With no number format chosen, amounts follow the system's region rather
  than the interface language, so English on a Swedish-region Mac writes
  19 955. Settings calls this "Follows the system". Dates still follow the
  language.
- Saved versus market on Wealth scales to the month's moves instead of from
  zero, labels every bar with its amount, and colours money taken out as
  money out. Its sentence reads "Money in and out" rather than "you saved".
- The debt-free plan shows a single plan, interest marked unknown and the
  debts that need a rate, while any debt has no interest rate. It also shows
  one plan when both strategies give the same date and interest, and only
  recommends one when they differ.

### Fixed

- A loan or card with no opening balance shows what was borrowed and paid
  back, counted over its whole history. Repayments dated ahead do not count
  until their day.
- The people config read from Firefly failed with a type error once the
  household split stored an empty map, since Firefly returns an empty object
  as a list. People, account ownership and the household split read it again.

## [0.17.0] - 2026-12-08

### Added

- A Wealth page draws net worth over time, split into cash, investments and
  home equity. Investment accounts can carry their current value, a home its
  value against the mortgage, and an account in another currency says how much
  of a change came from the exchange rate.
- A monthly review page compares a month with the usual before it, checks
  its closing balances, and marks it closed.
- Projection shows the FIRE number and the savings rate, and compares
  long-term scenarios side by side. It also marks when an income ends and how
  long savings last after that.
- Accounts count how many months the emergency fund covers and say how fast
  each account's money can be reached.
- Loans and cards plan a debt-free date across every loan and card, warn
  before a mortgage's fixed rate ends, and project the next credit card
  payment. Cards show their limit and how many months in a row they were paid
  in full, and a selected loan lists its recent transactions.
- A pay-cycle period runs from payday to payday. Any period length can be
  stepped through with the arrows.
- Shared household costs split between people, and each person picks their
  own main accounts.
- A bank statement (.xlsx or .csv) imports from Transactions or an account,
  matched against what is already recorded.
- After the same category change twice, the app offers to make it a Firefly
  rule.
- Budgets sum up with a pace tick, show the year as a grid and monthly bars,
  suggest limits worth a decision, and say what each has left. Categories
  show their monthly budget and open in their own page or a side panel.
- Jars have a panel with their moves and a fill date, say whether they reach
  their goal by its date, show on Ahead while being filled, and count in the
  tally. Ahead remembers the account picked.
- Repeating transactions are listed with pause and resume. A transaction can
  be duplicated and shows when it was added.
- The overview greets with an add button, leads with the everyday account,
  and carries raccoon notes. A money flow stream lights up on hover and opens
  to show what is inside. The raccoon dresses up for days across the year.
- The open account is ringed and can be checked against the bank.
- Sign in switches between profiles and password, asks for the password of
  anyone who has one, and links unlocking and creating storage.
- Sidebar entries fold, move and hide. On phones, More is a grid of pages.
  Interactive cards show in the toast slot, and History explains undo and its
  limit.
- One period now applies to the whole app. Pick it once in the header, step
  back or forward with the arrows, or choose a month, quarter, year, a range of
  dates or a preset. The dashboard, budgets, stats and transactions all follow
  it, and it is remembered between sessions.
- The dashboard shows where the period's money came from and where it went:
  income by category flows through to spending by category and to what was
  kept, with the same amounts listed beside it. When more went out than came
  in, the difference is shown as drawn from savings. It replaces the
  spending-only donut, and the cash-flow chart now uses the same blue for
  money in and orange for money out.
- Beside the balance, the dashboard's top row now says how things stand
  today rather than repeating the period: what is safe to spend each day
  until money next comes in, once dated bills are set aside; how many
  budgets are on track; and the lowest the balance gets over the next
  ninety days, or the day it would go below zero.
- Each budget's bar carries a mark for where today falls in the period, and
  once a fifth of it has passed, a line saying where spending lands at this
  rate. Earlier on it shows what is left to spend each day instead. A budget
  running ahead of the calendar turns amber and says so before it goes over.
- On a phone, a bottom bar puts Home, Activity, Budgets and More under the
  thumb, with a button in the middle to add a transaction. The header keeps
  search on a row of its own instead of squeezing it beside the controls.
- A text size setting (Standard, Large, Larger) in Settings, Appearance. It
  multiplies whatever size the system already uses.

### Changed

- French, Japanese, Portuguese, Swedish and Chinese now cover the agent keys, number and date formats, recent problems, people and avatars, and settings backup, which showed in English until now.
- A warmer, easier to read look: a cream background, Atkinson Hyperlegible
  Next for text and amounts (a typeface drawn for low vision, with figures
  that line up in columns), Comfortaa kept for headings, and muted text dark
  enough to read at 4.5:1. Money in, out and put aside keep the same blue,
  orange and green whatever accent is picked, and switches, checkboxes and
  segmented buttons now follow the accent instead of a stock purple. Roboto
  Slab is no longer bundled.
- The sidebar is light, with the open page marked by a soft accent wash, and
  the default menu is three open sections: Your money, Where it lives and
  Keep it tidy. A menu arranged in Settings stays as it was.
- The rest of the app follows the same look. Settings is grouped into named
- Screens gained what their boards promised. Accounts opens a side panel on wide windows. Loans and cards show a payoff planner. Piggy banks are cards you can add money to or take money from, with undo. Subscriptions total each month and year and show a payment calendar. Payees show totals and a detail panel. Categories split money out from money in beside a usual month. Ahead draws a cushion line and lets you try a what-if. History reads as a timeline. Settings lays its cards in two columns on wide windows. Server setup and unlock are translated. On narrow windows the header folds search and the person picker.
  sections. Sign in, server setup and unlock sit on one centred card. Ahead
  opens with today, the lowest point and where the balance ends. Stats,
  Accounts, Piggy banks, Subscriptions, Payees, Categories and History use
  the shared cards and rows. On a phone, Transactions fits the screen and
  totals money in and out without counting transfers, while keeping its
  collapsible months, separate incoming and inline edit.

## [0.16.2] - 2026-12-03

### Changed

- Builds on Flutter 3.50.1, with Android on Gradle 9.5, AGP 9.3 and
  Kotlin 2.4.

### Fixed

- `set_transaction_reconciled` and every other edit of an account's opening
  balance row no longer fail with a 422: the type is sent as
  `opening-balance`, the spelling Firefly III accepts on a write (#254).

- The Christmas and birthday hats sit on the raccoon's head instead of
  covering the whole logo (#259).

## [0.16.1] - 2026-11-19

### Fixed

- The MCP server picks a random base port in the IANA dynamic range
  (49152–65525) instead of hardcoding 8787, avoiding collisions with
  Cloudflare Workers / Wrangler and Caveman proxy runtimes. Existing
  installations on the old 8787 default automatically migrate away.

## [0.16.0] - 2026-10-27

### Added

- `check_connection` and the `backend` block of `get_capabilities` report
  `latency_ms`, the round trip of the API request they already make, beside
  `request_timeout_ms`, the ceiling a request is held to, and `via`,
  `direct` or `proxy_session`. Behind a sign-in gateway FireRaccoon is the
  only client that reaches Firefly, so a probe from outside times the
  gateway instead

- `create_recurrence` and `update_recurrence` take `splits`, one item per
  leg, so a loan payment can be one rule that pays principal to the
  liability and interest to the lender. Rows written ahead from such a rule
  are one group carrying every leg, and match the one bank row it pays out
  as

- Backups can be deleted several at a time. The Backups list has a checkbox
  per backup with select all, and the selection can be deleted or
  downloaded as one zip, sealed backups staying sealed inside it. "Delete
  older backups" takes 30 days, 90 days, a year or any number of days, says
  how many backups and how much space it frees, and asks first. Over MCP,
  `delete_backups` takes `backup_ids` or `older_than_days`, is a dry run
  unless told otherwise, and answers each id on its own. A prune by age
  never takes the newest complete backup

### Fixed

- `check_connection` and `get_capabilities` reported a server behind a
  sign-in gateway as connected and authorized, because the gateway's login
  page answered `/api/v1/about` with a 200. A web page, or an answer with no
  Firefly III version, is now `authorized: false` with the reason a data
  call would give, so a run checking its preconditions stops before the
  backup rather than at it

- Changing the payee, an account, the amount or the currency of a
  reconciled transaction in the edit panel said "Transaction saved" and kept
  the old value, since Firefly will not move money on a reconciled row. The
  row is now released for the change and reconciled again, as
  `keep_reconciled` does over MCP, and a failure to reconcile it again says
  so rather than reporting it saved

- `update_recurrence` read only the first line of a rule, so any change to
  a rule of several lines wrote it back as one and the rest were lost. Every
  stored leg is kept now, and one `amount` on such a rule is refused

- Saving a recurrence of several lines from its edit dialog, which shows
  the first line only, deleted the others. They are sent back as stored

## [0.15.1] - 2026-09-29

### Fixed

- Stats remembered the page as a link had opened it, so a visit from the
  Dashboard's Expenses card left it opening on expenses alone. Only a change
  made on Stats is remembered now, and what 0.15.0 saved is dropped, so it
  opens on this year's expenses and income until something is changed there

- Picking a person left Stats, the transaction lists and the Dashboard's
  spending showing everyone's expenses and income. A row counted for a
  person when either end was theirs, and the far end of a purchase or a
  salary, the shop's or employer's account, has no owners set, which counts
  as everyone's. Only the person's own asset and liability accounts decide
  it now

## [0.15.0] - 2026-09-29

### Changed

- Donut slices end round, each lying over the start of the next, as the
  first Stats donut did. A slice too narrow for a round end keeps flat
  ones, and so does the one before it, so a run of small parts still shows
  as thin wedges instead of disappearing under a neighbour

- Parts of a donut under half a degree each are summed into one Other slice
  per type, since they were too thin to see or point at. The list beside
  the chart still names every one

- Stats opens on this year rather than on the Dashboard's default period,
  which is usually a month and too short for the charts over time. The
  Dashboard's links to Stats still carry the period they were showing

- The side menu opens Stats the way it was last left, with the same period,
  types, filters, chart and split, and the app remembers it across restarts.
  Links from the Dashboard and elsewhere still open on what they name

- A screen waiting on its data shows the raccoon, hopping inside a spinning
  ring and dressed for the fun mode on, where it showed a bare spinner

- Expenses, Income and Transfers are one Stats page. Chips at the top pick
  which of the three it shows, any mix of them, and with income and expenses
  both on it the page gives the net of the two. It filters by tag and budget
  as it did by category, and by words: every word has to turn up on a leg for
  that leg to count, and the words narrow the totals and the donut, where the
  header search used to narrow only the list under them. A tag or budget on
  one leg of a split counts that leg, not the whole group. The side menu's
  Stats group gives way to a single Stats item, and a saved or imported menu
  layout that still names the three old pages is moved over on load. A link
  or bookmark to one of them opens Stats on the type that page showed, with
  its other filters kept

### Added

- Stats draws each type in its own hue: expenses in shades of red, income in
  shades of green, transfers in blue, the largest part darkest. Two new
  switches, kept on the device from one visit to the next, set how the types
  are laid out. Types or In detail picks between the types as a whole and
  what each is made of. Separated or Merged picks between a chart per type
  and one for them all: merged is a donut with the types inside and their
  categories around them, or each month's bars side by side with the net
  drawn as a curve across them. Donuts name each type inside the inner ring and
  each part outside on a line with its share, using the width beside the
  ring rather than cutting names short; hovering a part shows its full name,
  share and amount. Bars and lines answer a hover the same way, for the one
  thing under the pointer: the part of a stacked bar with its share of that
  bar, the bar, the net's curve, or the nearest line, in a card beside the month's bars that leaves them
  in view. Clicking an entry in the chart's legend switches that part, type
  or the net off and dims it there, and clicking it again brings it back.
  Shares and amounts follow the number locale. The Stacked
  chart gives way to In detail, which stacks each type by the split it is
  set to

- Stats breaks its totals down by tag, budget, account or payee as well as
  by category, from one Group by menu that also holds Over time. As a donut
  the parts are slices; as bars the months stand side by side, one bar per
  type, each cut by the parts in detail, so one month shows one group and a
  longer period one per month. The filter on the dimension grouped by
  narrows the chart but leaves the rest listed, as the category filter
  always did. A leg with several tags gives each an equal share, so the
  parts still add up to what was spent. Over time adds stacked bars, each type's bar cut by
  category, tag or budget, the six largest by name and the rest as Other

- Stats can lay its totals out over time as well as by category. Over time
  draws each type shown as its own bars or line, day by day, week by week,
  month by month, quarter by quarter or year by year, with the interval
  picked from the period unless chosen, an optional net series when income
  and expenses are both on, and a table of the same figures under the chart.
  Hovering shows the amounts, and a bar, point or row opens the transactions
  of that stretch. The layout lives in the link, and clearing the filters
  keeps it. Stats now opens on expenses and income together

- Category, tag and budget filters take several names at once on Stats, on
  the transaction list and on the projection's Leave out, and so does the
  account filter on Stats. The
  picker has a box per name with Clear and Apply, and a filter in use reads
  as the first name and how many more. Within one filter a leg matching any
  of the names counts; different filters still narrow each other. Links carry
  each name as its own query value, so a name with a comma in it survives

- The transaction list filters by category, tag and budget from pickers in
  its filter row, each with a chip to take it off again. A group is kept when
  any of its legs matches. Stats hands its tag and budget on when it opens the
  list, and a tag on the Categories & Tags page opens the list filtered to it
  rather than searched for its name
- The projection can leave flows out by category, tag or words, under Leave
  out below the sources it includes. Scheduled rows, recurrences and bills
  each carry the category and tags of what they were made from; a bill takes
  them from the past payment its accounts are read from. What is left out is kept
  with the other projection settings and travels in a settings export

### Fixed

- A change made right after launch, while the undo history was still being
  read from disk, could lose its undo entry: the load swapped its own list
  in for what had been recorded, and put back the history limit it read at
  start even when the limit had been changed in the meantime. Changes made
  during the load now go after the loaded ones, and the limit set last is
  the one kept

- Stats ignored the person picked in the header: switching to one person,
  or back to everyone, left every total as it was. It now counts only
  transactions touching that person's accounts, offers only their accounts
  in its account filter, and redraws at once, since the ledger is already
  on the device and nothing has to be fetched again. The transaction list
  had the same gap whenever a category, tag or budget filter was on (#224)

- A filter in use on Stats or Transactions looked the same as one that was
  not, so a page narrowed to a budget read like the whole ledger. A filter in
  use is now filled with the accent and has its own clear button, and the
  last type chip left on Stats keeps its selected look where it used to grey
  out as if it were off

- Searching for a tag found nothing. The search box says it reads tags and
  notes, but the local match never looked at either, and Firefly matches bare
  words against the description and group title only. The local match now
  reads every leg's tags and notes, and the server search also asks Firefly
  for `tag_contains:` and `notes_contains:` matches, so a tagged row turns up
  whether or not it has been scrolled into view (#215)

## [0.14.0] - 2026-09-21

### Added

- The dashboard's Focus tab carries a 90-day outlook and a budget summary
  where it had a bare 30-day line and a list of today's transactions. The
  outlook is the real forecast, the one the projection page draws from
  scheduled transactions, recurring items and bills, rather than last
  month's spending ruled forward: it names where the accounts land in ninety
  days, what that is against today, the low point on the way and the day the
  total goes under if it does. The budget card says what is spent against
  what was set, how many budgets are still inside, whether the spending is
  ahead of where the month has got to, and the ones running hottest

- The account picker on the projection page is a dropdown that filters as it
  is typed into. It was a plain text field with suggestions, so seeing what
  there was to choose from meant guessing a letter first. Clicking it now
  lists every open account, and typing narrows that list rather than replacing
  it

- The projection horizon goes as short as two weeks, stops at the 15th of next
  month, or runs to a date picked from a calendar. Every choice before this
  was a month end, so a forecast for the fortnight ahead or up to a particular
  day had to be read off a chart drawn to somewhere else. The picked date is
  kept while another horizon is chosen, and one that has gone by holds the
  forecast at today rather than ending it before it starts

### Changed

- The dashboard leaves closed accounts out. A closed account holds nothing
  and has nothing ahead of it, so it was a row of zeroes taking up a line

- The Focus tab is four cards in two rows rather than one tall column beside
  a short one: net worth with what it is made of and the savings rate, the
  90-day outlook, what the forecast has dated over the next month, and the
  budgets. The upcoming movements are new: the rent, the salary and the
  subscriptions that the figures elsewhere on the tab are made of, which
  until now could only be read on the projection page

- The dashboard's Accounts tab is one table instead of a month-end panel over
  a grid of the same accounts. Each account is named once, with what is in it
  now, where the month leaves it, the range around that, and the line between
  the two; the ones at risk sort to the top and the totals close the table

### Removed

- The speculative projection and the tab that chose it. It compounded a
  historical monthly average forward at a fixed 3% a year, which is a guess
  dressed as a forecast and sat one tab away from the real one, built from
  scheduled transactions, recurring items and bills. The projection page shows
  that forecast alone now

### Fixed

- Nothing in the top strip of a page responded to a click while the header
  search field had focus. Focusing it opens the suggestion box, and on an empty
  query that box holds only the hint naming what the current page can be
  searched by. It still covered what sat under it and took every click landing
  there, which on the dashboard is exactly where the Insights / Accounts /
  Focus pills are. The hint no longer accepts pointers, so the click reaches
  the page and the box closes along with the focus it follows

## [0.13.0] - 2026-09-18

### Added

- The recurring transaction form sets the banking-day rule: an anchor, a day of
  the month or a weekday counted from either end, an adjustment to the banking
  day before or after, and which calendar decides what is shut. It shows the
  next three dates the rule produces, so a rule can be checked against a
  calendar rather than reasoned about. Until now the rule was reachable only
  through MCP, while the forecast reading it was in the app

### Fixed

- The schedule rule showed up as raw text in a recurrence's notes field, where
  it reads as junk and one keystroke would put the schedule silently back to
  the day number Firefly stores. It is a marker rather than prose, so the form
  now keeps it out of the field and writes it back on save

## [0.12.0] - 2026-09-18

### Added

- `schedule_rule` states a monthly schedule Firefly has no way to store: an
  anchor, a day of the month or an nth weekday counted from either end, plus an
  adjustment to the previous or next banking day, read against a banking
  calendar. "Last banking day of the month" and "the last banking day on or
  before the 25th" are one rule each now, where a fixed `moment` was a day or
  three out every month and the rows written ahead inherited the error. The
  rule rides in the recurrence notes and FireRaccoon's own expansion honours
  it, for the prognosis, the projection and the write-ahead; Firefly's
  repetition stays underneath as the fallback. The `SE` calendar counts
  Midsummer Eve, Christmas Eve and New Year's Eve as shut, because Swedish
  banks settle nothing on them

- `update_recurrence` and `delete_recurrence` name the transactions FireRaccoon
  has already written ahead from the rule. Firefly records no link from such a
  row back to the rule that produced it, so correcting a rule whose amount had
  drifted was one call and then a hunt for the rows already on the books, with
  nothing in the answer saying they existed. Both tools now report each row's
  id, date, description and amount, and `update_future_transactions` /
  `delete_future_transactions` bring them along. Both default to off, so
  nothing is rewritten silently. Where the schedule itself moved, each row also
  carries `moves_to`, the date it would take, and taking them along moves them
  there; a row the new schedule has no occurrence left for comes back as
  `no_longer_scheduled` and is left where it is rather than deleted on a guess.
  A row written ahead now carries the rule's id in its marker rather than a
  constant shared by every row

### Fixed

- Any MCP write to a recurrence reset the fields the tool schema did not carry.
  `weekend` was the visible one: a rule set in Firefly to move a weekend
  occurrence to the Friday before came back as "create anyway" after a call
  that only meant to change the amount, because the input serialised its own
  default every time. The foreign amount and the line's own id went the same
  way, Firefly replacing a recurrence wholesale rather than patching it.
  `update_recurrence` now reads the stored rule first and merges over it, so
  only the fields actually passed change, and `weekend` is a parameter on both
  create and update with the four values Firefly offers

## [0.11.1] - 2026-09-18

### Fixed

- The `Balance` column inside an Upcoming section was short by that section's
  own net on every row. The column walks backwards from the newest row, so it
  has to start where that row leaves the account, and it started instead at the
  balance Firefly reports as of today, which holds the settled rows and none of
  the upcoming ones. Every upcoming row was therefore subtracted a second time.
  The section header was right throughout, since it walks forward from the same
  figure, so two columns on one screen disagreed. On a credit card the effect
  read as a data fault rather than a display one: the payback row showed the
  account no better off after a transfer in of its whole debt, and the row
  below it showed roughly twice the real debt

## [0.11.0] - 2026-09-16

### Changed

- `get_account_balance_history` answers per account, keyed by account id, each
  point carrying the date its bucket closes, the balance at that close, and the
  earned and spent beside it. It used to pass Firefly's balance chart straight
  through, which is two datasets labelled `earned` and `spent`, summed across
  every account asked for, with the dates dropped. A tool for charting or
  comparing month ends returned no balances, no dates and no account labels,
  and a seven-day window came back as eight buckets, so the series could not be
  aligned by counting either. It is built now from one balance read plus one
  pass over each account's transactions, rather than the call per date that
  asking Firefly for every close would cost
- `store_reconciliation` counts every row in `transaction_ids` toward the net,
  whatever its date. `start_date` and `end_date` record the statement period
  and date the correction; they no longer decide which rows count

### Fixed

- A selected row dated outside the reconciliation window was left out of the
  net and its amount surfaced as the gap, while the same row was still marked
  reconciled and still took its leg in the payback. A card closing on the 15th
  posts a purchase dated the 15th onto the next invoice, so the rows an invoice
  settles straddle any window drawn around them, and a straddling purchase was
  indistinguishable in the answer from a real balance defect
- Money came back as raw binary floats, so a statement that balanced exactly
  read as a gap of -9.09e-13 and a payback whose legs sum to 5522.18 read as
  5522.1799999999985. Sums are rounded where they are taken, to the account's
  own currency decimals, so `gap == 0` means the statement is explained and
  needs no tolerance of its own
- `store_reconciliation` answers an unwritten correction with
  `correction_error_code`, so a caller can branch without parsing prose:
  `reconciliation_account_missing`, `reconciliation_accounts_unreadable` or
  `correction_refused`. The missing-account message now says Firefly's API
  cannot make the account rather than only pointing at its interface, and
  `create_account` explains the same when asked for the type. Checked against
  6.7.1: the account endpoint validates the type against the keys of
  `firefly.subTitlesByIdentifier`, which has no reconciliation, and the empty
  far side reaches the validator as an empty name rather than as no name
- The transaction walk keyed groups by consecutive runs in Firefly's response.
  Firefly paginates journals, not groups, so a group whose legs arrived
  non-contiguously became several entries sharing one id, each carrying its own
  fragment's total. An id that is no longer unique drops a fragment in anything
  keyed by it, and a six-leg bill reading as two three-leg ones turned the
  check that a recurring split still has all its legs into a false finding.
  `create_backup` wrote the same shape. Groups are keyed by id now, so the
  order Firefly answers in does not matter

## [0.10.1] - 2026-09-15

### Fixed

- `get_account` and `get_accounts` dropped `liability_type`,
  `liability_direction`, `opening_balance` and `opening_balance_date`, which
  `update_account` writes and `export_firefly_data` has always carried. Every
  liability read as one nobody had configured, and the obvious answer cost real
  time: set the fields, `update_account` says `ok`, the read still says null,
  and nothing changed because nothing was wrong. Seeing how a liability stood
  took a whole-ledger export. All four are read back now
- Setting an opening balance on a liability crashed Firefly with `500 Undefined
  array key "liability_direction"` unless the liability fields were restated in
  the same call. Firefly decides the sign of the balance from the direction and
  reads the key off the payload without checking it is there, on the one path
  that writes an opening balance. FireRaccoon sends the stored direction with
  any opening balance it writes to a liability, which also fixes editing one
  from the account dialog, where the direction only travels when it changed
- An account id stated on `update_transaction` could not override the stored
  name on that side. Firefly tries the id first but falls through to the name
  when the id names an account the transaction type will not take, so moving a
  row to an account by id either landed on the name's account or was refused
  for an account nobody had mentioned. The two halves were asymmetric: a name
  replaced a stored id, an id lost to a stored name. Either half now drops the
  stored other, on the group and on a leg named in `splits` alike, and a leg of
  a create stating one half no longer inherits the group's other

## [0.10.0] - 2026-09-15

### Fixed

- A correction could not be written at all. Firefly puts the other side of one
  against an account it keeps per asset account and names itself, currently
  `<account> reconciliation (<currency>)` and on older versions the bare
  `<account> reconciliation`. FireRaccoon guessed that name without the
  currency, Firefly searches for the name it is given and refuses the write
  when it finds none, and the account FireRaccoon then tried to create was
  refused too: its API takes asset, expense, revenue, cash and liabilities and
  no other type. Leaving the far side empty instead, which is how Firefly's own
  interface has its journal factory fill the account in, does not survive the
  REST layer either, where an absent name reaches the validator as an empty
  string: Firefly looked for an account called nothing and answered `Created
  zero transaction journals`. The correction now names both sides, and the
  account is read with `GET /api/v1/accounts?type=reconciliation` and matched
  on both names Firefly has used, since an account keeps the name it was made
  with. One its interface has never reconciled has no such account and the API
  cannot make one, so the rows stay marked and the warning says to reconcile
  that account once in Firefly first. `create_account` and `update_account` no
  longer offer a `reconciliation` type they could never write, and
  `get_accounts` takes `reconciliation` among its types so these can be read
  back
- `store_reconciliation` marks the rows before it writes the correction, so a
  correction Firefly refuses, which is any against an account that is not an
  asset account, used to report the whole call as failed and say nothing about
  the reconciliation that had happened. The rows stay marked, the call answers
  `ok`, and the unwritten correction is named under `warning` with the reason
- Taking a category off a transaction needed `category_name` and `category_id`
  emptied in the same call. Either one alone answered `ok` and changed nothing:
  the other half was sent back carrying its stored value, and Firefly resolves
  whichever half still has one. Emptying either now clears both, on a leg named
  in `splits` as well. A removal the ledger did not take is reported the way
  every other unapplied field is, as `not_applied` naming the field that was
  emptied, rather than answered as a success

## [0.9.0] - 2026-09-14

### Added

- The piggy-bank CSV is written from the API when Firefly cannot export it.
  Firefly 6.6.6 answers `GET /api/v1/data/export/piggy-banks` with a 500 of
  its own, from reading a repetition its repository has declared end-of-life,
  and the lines are unchanged on `develop`, so since 0.8.0 every backup was
  complete with `failed_exports` naming the file and the file was still
  missing. `GET /api/v1/piggy-banks` carries everything the CSV would, so
  `csv/piggy-banks.csv` is built from that, one row per account a piggy bank
  saves on, and its manifest entry carries `source: fireraccoon` and the
  export's error under `export_error`, so a reader knows whose columns to
  expect and why. `failed_exports` is empty on a healthy instance

### Fixed

- `store_reconciliation` on a credit card took the payback alone and never
  computed a gap, whatever `start_balance`, `end_balance` and
  `create_correction` said, so a card whose ledger had been a fixed amount
  off the bank's closing balance since before the imported history could not
  be put right through MCP. The card path now computes the gap over the
  statement window the way the asset path does, with the payback dated after
  the close and no part of it, and writes the correction against
  `<account> reconciliation`. `payment_account_id` and `payback_date` go
  together and can both be left out, so a statement whose purchases were paid
  back long ago is reconciled and corrected without a second payback for
  them, which is how such an offset gets one correction at the first
  statement that proves it. Half a payback, or one asked for on an account
  that is not a card, is refused rather than ignored

## [0.8.0] - 2026-09-13

### Added

- A history entry opens on what it changed. Both sides of a change are stored,
  so the detail is the exact difference between them, field by field, as it
  was and as it became, and it can be taken back from there: any entry, not
  only the last one. Reaching something from last week through undo meant
  undoing everything done since, which is somebody's work. Taking one change
  back is recorded as a change of its own, so the list stays a record of what
  happened in the order it happened, and the revert can itself be undone
- `update_transaction` takes `splits`, so one leg of a split group can be
  changed without touching the others. Each entry names its leg by the
  `journal_id` `get_transaction` reports for it and states only what changes;
  a leg the list leaves out keeps everything it has. This is what a loan whose
  amortisation and interest sit in different categories needs, and what a split
  that pays for someone else needs: a leg carrying a budget beside a leg that
  must carry none. Both were unwritable while every bookkeeping field reached
  every leg of the group. The whole group still goes back out with each leg
  carrying its own id, so nothing is deleted, and the readback names a leg
  Firefly declined as `splits[0].budget_id`
- `get_card_settlements` reads the link notes on a card's paybacks back.
  Every leg of a payback the app writes names the purchase it settles, and a
  netted one names every row, refunds included, but nothing read the notes,
  so no view could say which purchases a payback settled or which purchases
  no payback had settled yet, and a year of paybacks written by hand as single
  untitled legs went unnoticed. The tool lists each payback with the rows it
  settles, marks one carrying no links as `linked: false`, and lists under
  `unsettled` the purchases and refunds dated before the last payback that no
  payback links. `get_transaction` lists the same ids under `settles`. Rows
  from before the raccoon rename spell the note with one `c`, and both
  spellings are read. The reconciliation panel says how many older paybacks
  on the card link to nothing while a new one is being prepared
- `update_transaction` takes `keep_reconciled`, so an amount or an account on
  a reconciled row can change in one call. Firefly will not move the money on
  a reconciled journal, and following the guard meant two writes, release with
  the change and then set the flag back, with the row sitting unreconciled in
  between: at eight seconds a write that doubled a batch, and a run that died
  in the middle left the row that way. The release now goes out with the
  change and a second write puts back the flag each leg had, so a partly
  reconciled group comes back partly reconciled. The answer lists the steps,
  and a second write Firefly refused comes back as `left_unreconciled` naming
  the row to finish
- `merge_tags` moves every transaction from one tag onto another and removes
  the tag it empties. Firefly has no merge endpoint and refuses a rename onto a
  name already in use, so two tags meaning the same thing had nowhere to go and
  one of them stayed in the list forever. A tag sits on a leg rather than on
  the group around it, so only the legs carrying it are rewritten and the rest
  of a split keeps its own tags. It writes once per transaction group and
  reports the rows without writing while `dry_run` is true, which is the
  default

### Changed

- The arrow between the two accounts turns a payment round. Money out becomes
  money in, the two accounts trade places so the payer stands where a payer
  belongs, and the type goes with them. Editing a transaction offered no type
  selector at all, and changing the type on its own would have left the payee
  paying itself. A transfer still just exchanges its two ends, and a flow that
  opened the panel with the type already decided does not offer to undecide it
- The amount says which way the money goes: a minus for what leaves, a plus in
  the colour the lists use for what arrives, and nothing on a transfer, which
  moves money between two accounts of your own
- An amount carries the currency it is in, inside the field and changeable
  there, on a transaction and on a recurring rule alike. The currency was a
  row of its own, behind the optional fields on a transaction and above the
  amount on a rule, so a figure in krona and a figure in euro read exactly
  alike until somebody went looking. The picker shows the code where there is
  room for three letters and says which currency that is when it opens
- A transaction is laid out in pairs on a wide panel: amount beside date, the
  other party beside the account the money moved through, budget beside tags,
  then category beside the description. The date used to take a whole row for
  eight characters of value while the accounts sat on rows of their own. The
  account pair is ordered by what each end means rather than by which side of
  the journal it is, so a deposit leads with whoever paid just as a withdrawal
  leads with the payee, and a transfer keeps the exchange arrow between its two
  accounts
- Tags are chips on a transaction and on a recurring rule, rather than a
  comma-separated string. Each carries a cross that takes it off, tapping one
  puts it back in the box to retype, and a tag typed and then left sitting
  there is kept rather than dropped on save. Getting the commas right was the
  person's problem before, and taking the middle tag out of three meant editing
  a string in the middle
- `export_firefly_data` answers with its collections at the top level instead
  of under an `export` key of their own, so the accounts and transactions of a
  snapshot sit where the tool for each already puts them. `create_backup` and
  `get_backup` answer with the manifest's own fields the same way, under the
  `backup_id` the rest of the backup tools take rather than the manifest's
  `id`. `list_backups` still carries whole manifests in its rows, since a list
  of them cannot be flattened
- `update_tag` refuses a name another tag already carries before it writes,
  and names `merge_tags` as the way to fold the two together. Firefly answers
  such a rename with a 422 saying the name is in use, which is true and says
  nothing about what to do instead

### Fixed

- Every backup read `complete: false` because Firefly 6.6.6 answers its own
  piggy-bank CSV export with a 500, and `complete` meant every part written.
  A restore reads the snapshot and never opens a CSV, so `complete` now says
  whether the snapshot was written and the exports Firefly could not produce
  are named under `failed_exports`, with the reason still under
  `entries[].error`. `verify_backup` lists such an export under
  `never_written` rather than calling a backup that is exactly what its
  manifest describes damaged. `create_backup` and `list_backups` also stamp
  `taken_at` the same way now: a manifest read back holds its moment as a UTC
  instant, and the stamp is rendered in the recorded zone instead of in
  whatever zone the instant happened to be in
- `update_transaction` dropped a payee given by name. The stored journal
  carries the id of each account, and the call merged that id with the new
  name and sent both, so Firefly resolved the id and discarded the name: the
  description and category in the same call moved, the payer stayed, and the
  answer was `ok: true`. A name stated without an id now drops the stored id
  for that side, on a leg named in `splits` as well, and a leg of a create that
  names its own account no longer inherits the group's id. An account Firefly
  kept regardless is reported as `not_applied`
- `reconciled: false` on a split group left every leg reconciled. It is the
  documented way to release a transaction and move its money in one call, and
  on a group the flag stopped at the top level: Firefly kept each leg
  reconciled and dropped the amounts the call was releasing them for
- `get_dashboard_kpis` would not take a period. Its enum of periods was built
  through a helper that reads a JSON list off an argument map and answers an
  empty list to anything else, so the schema offered an enum no value could
  satisfy and the parameter could not be passed at all

## [0.7.0] - 2026-09-10

### Added

- Last year and the last three years on a budget. A budget kept by the year had
  nowhere to be looked at between this year and all time, so seeing what one did
  last year meant picking the dates by hand. Both are whole calendar spans, and
  the last three years takes this year and the two before it so it covers
  everything the options above it cover: read as the three finished years
  instead, a budget being spent against right now would vanish from it
- The accounts a piggy bank saves on can be searched. Picking two out of forty
  meant scrolling a column of checkboxes. A ticked account the search hides
  stays ticked, so typing cannot quietly drop a selection

### Fixed

- A budget kept over a longer period than the one being viewed reported
  nothing. Firefly scopes a budget's spend to exactly the window it is given,
  and the screen gave it the viewed range whatever the budget was kept over, so
  a budget of 220,000 a year looked at in September was asked about a twelfth
  of its own period: nothing spent, nothing to spend. Such a budget is now
  asked about the calendar period it belongs to, grouped so that this is one
  extra request per distinct cadence rather than one per budget
- A currency symbol made of letters ran into its amount. `kr16,880.00` reads as
  one token rather than a price, which is what every figure on a krona ledger
  looked like. A symbol ending in a letter takes a space now; punctuation takes
  none, since nobody writes a euro sign followed by one
- The budget card overflowed at phone width. Its spent figure and its limit
  line were fixed width against each other, with nothing able to give, so the
  wider text spilled off the row

## [0.6.0] - 2026-09-10

### Added

- `delete_budget_limit`. Get, create and update were all there and delete was
  not, at every layer, so a budget could gain per-period limits and never lose
  one. Moving a budget between cadences was impossible rather than awkward: the
  old monthly limits stay behind, a yearly one alongside them double-counts the
  period, and widening a single stale limit into the yearly span does nothing
  for a budget carrying nine of them
- `get_budgets` takes a window. Firefly computes spend only over a window it
  was given and answers an empty array without one, so every budget reported
  nothing spent, which reads as "no transactions are attached" when 798 of them
  are. A window always goes out now, the caller's or the whole ledger, and the
  one used comes back with the answer, because an all-time figure against a
  monthly limit is only interpretable if the response says so
- `create_account` makes a reconciliation account, and
  `store_reconciliation` makes the one its correction needs. A correction puts
  its other side against `<account> reconciliation`, which Firefly creates only
  from its own interface, so on a ledger that had never reconciled an account
  there was nothing for the correction to name and no way through the API to
  make one
- Exports save where you put them on macOS, Windows and Linux. A share sheet on
  macOS is `NSSharingServicePicker`, which lists applications to send a file to
  and has no save-to-disk service for JSON, so an export asked which app should
  receive it and never offered a folder. Phones and the web still share, having
  nowhere to save. Dismissing the dialog now reports nothing, which the old flow
  could not express: it wrote the file before opening the picker
- The refresh control sits in the header beside undo and redo, so it is on
  every page rather than the three that carried their own. It takes the account
  from the route exactly as pull-to-refresh does, so a view filtered to one
  account still reaches that account's own paginated list. The view-mode label
  gives way at phone width, where the header has no room for a fourth control
- A write reports what Firefly stored rather than what it was asked, so
  `update_transaction` and `update_budget` compare the response against the
  request and answer `not_applied`, naming the fields, with the stored entity
  attached. An agent cannot see the interface, so a response that echoes the
  request is indistinguishable from a change

### Fixed

- A split group could not be edited, and editing one destroyed it. Firefly
  identifies a leg by `transaction_journal_id` and reads a missing one as a new
  split, deleting every journal the update did not name, so a group-level edit
  replaced all its legs with copies under new ids. Anything keyed to a journal
  went with them, including the payback link a credit-card reconciliation
  writes and the leg ids `match_statement` hands out. On a reconciled leg it
  failed outright. Bookkeeping stated for a group now reaches every leg, while
  amounts, descriptions and accounts stay with the leg that owns them
- Every date landed a day early. An explicit offset was appended so the server
  could not reinterpret the instant, and that is what moved the day: midnight
  at +02:00 is 22:00 the day before in UTC, which is the day Firefly stores and
  reads back. An edit that never mentioned the date moved it too, because the
  day just read off the wire went back out the same way. No offset is sent now,
  which is the other half of what the read already does
- A category named on an update was discarded. The new name went out beside the
  id it was meant to replace, and Firefly resolves the id, so recategorising by
  name reported success and changed nothing
- A budget read as euro on a ledger that is not. The model fell back to a
  hardcoded euro for a budget whose auto-budget currency Firefly reports
  nothing for, which is every budget nobody chose one on, so the budgets screen
  and the dashboard showed euro over figures in the ledger's own
  currency. Nothing is invented now, and a caller that has to show one falls
  back to the primary currency
- A budget's currency never changed. Firefly accepts
  `auto_budget_currency_code` and stores nothing from it, so the code alone left
  every budget on the instance default. The id it does read goes with it
- Clearing an auto-budget is refused rather than reported as done. Firefly
  cannot express it, so the old schedule survived either way
- A budget's live limit does not follow its amount, and now says so. Firefly
  keeps that limit independent of the rule on purpose, since rollover and
  adjusted compute one from what the previous period left, so it is reported
  rather than overwritten
- A piggy bank's target date was invisible and then wiped. The response never
  carried the field, so a target date that was set read as absent, and the
  update took the date from the arguments with no fallback to the stored value,
  so any edit that never mentioned it cleared it
- A failure raised from a dialog was invisible. A SnackBar draws inside its
  Scaffold, under any dialog route and its scrim, so a message arrived exactly
  where it could not be read. All 63 call sites go through one helper that
  draws above every route, carries Firefly's own words rather than an
  exception's rendering of them, and keeps a copy in the diagnostics list
- A web build in server mode dialled Firefly from the browser. The backend URL
  was rewritten to the same-origin proxy only for one hardcoded hostname, so
  every other address was fetched directly, which cannot reach a backend on the
  server's own network: a container name does not resolve in a browser and a
  plain-http address is blocked as mixed content on an https page. The path it
  rewrote to was wrong as well. The plain-http refusal follows the same fact and
  is lifted where the server does the dialling, so an internal address can be
  saved without the toggle and in any order
- A backup could not be taken while the server was struggling. Both
  whole-ledger reads ran against the ordinary 45-second per-request ceiling,
  and a page off a loaded Firefly has been measured at 6 to 30 seconds. They
  ask for three minutes now, and are tried twice rather than three times,
  because the ceiling is per attempt. Every write keeps the short ceiling,
  including those in a restore, whose plan is read through the long one
- `match_statement` demanded `amount_format` from an export it could not read
  wrong. A grammar is voted for only when the other cannot read an amount at
  all, so a column of separator-free whole numbers voted for neither. Where
  every amount reads the same either way the choice cannot change a figure, so
  one is taken; an amount that reads two ways, or a corpus nothing can read,
  is still a refusal
- A split group reported whichever leg Firefly returned first as its
  description, and the order is not stable between reads, so it changed on its
  own. The group's title goes there, and the legs keep their own
- A Firefly-paged response says how many rows it carried. The total counts
  journals while the rows are groups, so fewer rows than the total read like a
  truncated page
- The web Docker image could not build against the raised SDK floor. Every
  published Flutter image was still on Dart 3.12 while the floor had moved to
  3.13, so the image stopped resolving and 0.5.0 went out without it. The
  toolchain is cloned at one tag now rather than floating on `:stable`, which
  is what let it drift behind the floor
- The pre-commit coverage gate failed on coverage that was not missing. It
  never emptied `packages/*/coverage`, and a hit map written against another
  tree's line numbers lands its hits on the wrong lines: MCP read 76.4% against
  a 99% floor and 99.1% on a clean run

## [0.5.0] - 2026-09-09

### Added

- Sign in to a Cosmos Cloud route that stands in front of Firefly III. Cosmos
  gates a protected route on one cookie, `jwttoken`, which only its own
  `/cosmos/oauth2/detect-callback` mints at the end of an interactive login, so
  signing in opens the route in a web view and reads that cookie back out. The
  Firefly token is unaffected and still travels in `Authorization`, which the
  Cosmos proxy leaves alone. The cookie is kept in the same keychain item as
  the Firefly credentials, sent only to the route host it was minted for, and
  dropped as soon as Cosmos stops accepting it
- Android, iOS, macOS and Windows use `flutter_inappwebview`; Linux has no
  implementation there and uses the webkit2gtk window the Linux build already
  links. On the web there is nothing to do, because the browser carries the
  cookie itself
- Every package is at its latest, and the SDK floor moves to Dart 3.13 to let
  three of them get there: `very_good_analysis` 11, whose stricter lint set the
  code already passes, `mockito` 5.8 and `build_runner` 2.16. CI builds on
  Flutter 3.47.2
- The MCP server's port range can be moved. It already walked ten ports from
  8787 and took the first that bound, so a taken port never needed attention,
  but the walk always started in the same place and had nowhere to go if
  something owned the whole range. Settings takes the starting port
- Each package resolves its own dev dependencies in CI and in the pre-commit
  hook. Only the app and `app_backend` were ever resolved, and the engine and
  MCP packages analysed at all because `package:test` happened to reach the root
  config through the app's own dev chain. Changing that chain took it away and
  turned a clean tree into 3706 errors
- The Android build moves to AGP 8.13. AGP 9 removed
  `getDefaultProguardFile('proguard-android.txt')`, which the web view plugin
  still calls, so the build failed while evaluating that plugin before any of
  this code was compiled. The plugin's 6.2 line fixes it and fails to compile
  on macOS instead, in every prerelease so far, so the plugin is held to 6.1 as
  a family and the toolchain gives way rather than the platform
- The embedded MCP server carries the session the app holds, so an agent
  reaches a gated route through the same door. It never signs in itself, since
  that needs a person. `get_capabilities` reports whether a session is held, and
  a probe that meets the sign-in page says so rather than calling a running
  server unreachable

### Fixed

- A load that failed while the server was unreachable reported whatever the call
  happened to throw. A 404 from a request that never had a working connection
  behind it describes the symptom; the disconnected server is the reason, and it
  is the one shown now
- A screen kept last time's failure on show while it was already asking again,
  which reads as stuck. Retrying shows the loading indicator
- Signing in to Cosmos left the connection untested until someone pressed the
  button again. Signing in is only ever done so the connection works, so the
  answer is what comes back
- The Linux packages never declared the web view they have always linked, so a
  `.deb` or `.rpm` could install on a host where the app would not start

## [0.4.0] - 2026-09-08

### Added

- MCP reports the state of the Firefly connection instead of failing with it.
  A tool that needed Firefly and had nowhere to ask used to throw, and the
  socket error underneath reached the agent as an opaque `tool_error`: read
  that way an agent retries, or concludes the ledger is broken, when the answer
  is that nobody has connected a server yet. Tools now answer `not_connected`,
  `backend_unreachable` or `backend_unauthorized`, each with what would fix it
- `get_capabilities` and `check_connection` report which server is connected,
  which Firefly version it runs, which app release is asking, and how many users
  the instance holds. Both keep answering while the backend is down, which is
  the point of them. The user count needs an owner's token, so a viewer gets the
  rest of the status and no count

- A plain http server is refused unless it was deliberately chosen. The
  connection test already refused one, but a settings import, an OAuth sign-in
  and the debug `.env` fallback all reached the credential store without going
  near it, so an unencrypted server could be saved three ways the rule never
  saw. The scheme is the only thing consulted: where a host resolves says
  nothing about whether the bytes are encrypted
- The connection carries a lock wherever it is reported, closed and green over
  https and open and red over http, and the server in Settings is badged for as
  long as it is unencrypted. Turning the switch on says what it costs at the
  moment of turning it on

### Fixed

- The installed macOS app could not read the connection it had saved. The
  release entitlements sandboxed it, and a sandboxed app is confined to its own
  keychain access group unless it carries `keychain-access-groups`, which only
  signs with a development certificate. Every launch found an empty store and
  asked for a server that had already been connected
- Screens no longer put `Error loading data: Exception: Not connected to
  Firefly III` in front of someone who has not finished setting up. Nothing has
  failed at that point, so the disconnected state now says what it is, shows
  what to do about it, and offers a way to Settings. Raccoon Mode has its own
  words for it
- A locked credential store was reported as an error rather than asked about.
  The connection was saved and still there; the keychain had simply relocked,
  its prompt had gone unanswered, or the session behind it had timed out. The
  screens now say what is waiting and offer to ask again, for anyone who has
  just unlocked it and does not want to wait for the next connection poll
- A refusal Firefly sent was reported as a server nobody could reach. Both
  arrive with no status code attached, so anything reading a missing status as
  "nothing answered" called a 404 from a server that was up and talking a
  network failure

## [0.3.2] - 2026-09-03

### Fixed

- A subscription whose schedule falls after the 10th of the month could not be
  edited at all. Firefly stamps its dates with the server's offset, so one due
  on the 27th arrives as `2026-10-27T00:00:00+01:00` and was read as an instant
  that is the 26th. That day was what the form showed, what the monthly
  repetition took its day from, and what the next save would have written back,
  so renaming a subscription sent a schedule nobody had touched, into an
  update-only rule that caps a repetition day at 10. Dates now keep the calendar
  fields the server wrote, in recurrences, bills, budget limits, piggy banks,
  opening balances and transactions alike
- Text in a field carrying a suggestions dropdown kept the previous frame
  underneath the new one until a resize or a scroll cleared it. The dropdown
  library never subscribed the field's render box to the link it holds, so the
  dropdown's geometry could change without the field beneath ever being marked
  dirty

## [0.3.1] - 2026-09-02

### Fixed

- Settings from before the name was spelled FireRaccoon are recovered rather
  than left stranded. The keys are read out of the store in use, which covers
  the web and anything else that kept its store across the rename, and fun mode
  is carried by value as well as by name. The old application support directory
  is read once, which brings back the undo history, the custom avatars and any
  backups taken before the rename. The people config and the account
  classifications are also asked for under the old name in Firefly, which is
  the only recovery a phone or a sandboxed desktop has, since the bundle
  identifier changed on both and neither can reach the store the old build
  wrote to
- People and account classifications held in Firefly never reached a fresh
  install. The read fired at the end of hydration, which runs before the
  credential read answers, so it found no connection and nothing scheduled
  another: the person picker stayed on All People however much the server held.
  Both are read again when the connection appears
- A preference Firefly has never stored read as an error rather than as unset,
  because 6.6.6 answers a name it does not hold with 401 Unauthenticated rather
  than 404. The credential is confirmed against `/api/v1/about` before a refusal
  is taken for an absence, so a first run is not reported as a rejected token
  and an expired token is not reported as an empty setting
- A refused or malformed read of either setting no longer passes in silence,
  where it looked exactly like having no connection yet. Keeping the local copy
  is still right; saying nothing about why was not

## [0.3.0] - 2026-09-02

### Added

- Backups of a Firefly ledger, from Settings or over MCP. A backup is two
  halves: FireRaccoon's own versioned snapshot, which a restore reads back, and
  Firefly's CSV export, which is the only copy of rules and budget limits an API
  client can reach. Named for the moment it was taken with the offset kept, so a
  stamp still reads a year later from a machine in another zone. Neither half
  reaches the database, the attachments or the instance key, and the manifest
  says so rather than leaving it to be discovered at restore time
- Restoring a backup, planned before anything is written. What the ledger lost
  is recreated, what differs is written over, and what was added since is left
  alone unless asked for, because that is the one step running the plan again
  cannot undo. A recreated row comes back under a new identifier, so everything
  naming the old one is repointed and the mapping is reported. A fresh backup is
  taken before it writes, and a backup taken as a different Firefly user is
  refused
- A password on a backup seals the snapshot and every CSV with AES-256-GCM under
  a PBKDF2 key, the same construction the settings export and the server's
  DATA_DIR already use. The manifest stays readable, because a list of backups
  has to be readable to be a list. Restoring, verifying or reading a file out of
  a sealed backup asks for the password
- Verifying a backup, which writes nothing: whether it is still what its
  manifest describes, down to a digest per file, and then how far the ledger has
  moved from it, counted by row
- Progress while a backup or a restore runs, counted in requests and shown as a
  bar and a percentage. A backup of a 19,420-transaction ledger takes about two
  and a half minutes, and a percentage only appears once there is one to give: a
  page walk cannot say how many pages there are until the first comes back
- Five MCP tools for all of it, so an agent can take a backup before a bulk
  change and put it back afterwards: `create_backup`, `list_backups`,
  `get_backup`, `verify_backup`, `restore_backup`. Taking, removing and
  restoring are write-gated
- Server mode keeps backups in the sealed `DATA_DIR`, reached over four backend
  routes, so every client of one server sees the same list

### Fixed

- The backup list stayed empty after an agent took one over MCP: it reads the
  same store the tools write to, and nothing told an open screen about it
- The reused passphrase dialog offered to "Export settings" when what it was
  asking for was a backup password

## [0.2.1] - 2026-08-30

### Added

- Numbers and dates can be written in conventions of their own, chosen apart
  from the language the app is in. One locale used to decide all three, so
  reading it in English imposed American amounts and American dates on someone
  who writes neither. Both default to following the language, so nothing moves
  until the setting is opened, and every option shows what it would produce
  rather than only naming itself

### Fixed

- The undo history was always empty on the web, so nothing could be undone or
  redone there and the History page listed nothing. Local history was written
  through a store whose web implementation drops every write and answers every
  read with nothing, so it was never saved and never read back. It is kept in
  local storage there now, and in a file everywhere that has one

## [0.2.0] - 2026-08-30

### Added

- Settings lists what has failed since the app started, with a button to copy
  it. A failed write used to say its piece once and vanish, and nothing kept a
  copy, so the only account of why Firefly refused something was the server's
  own log. The list holds warnings and failures, not ordinary traffic, is
  redacted on the way in and keeps an error's type rather than the error
  itself. It is never written to disk and never sent anywhere

### Fixed

- On a phone the header was laid out underneath the status bar, so the menu,
  the search field, the people selector and the undo controls sat where the
  system takes the taps. The whole top row was unusable on Android
- Choosing "All People" in the person selector did nothing. The menu reported
  that entry the same way it reports being dismissed, so the filter stayed on
  whoever was selected with no way back to everyone
- A transaction could be saved against the wrong one of a payee's two accounts.
  Firefly keeps an expense account and a revenue account under one name for the
  same counterparty, and a typed name matched whichever came first regardless
  of which end it was filling, so Firefly refused the write outright and
  nothing was saved
- A split transaction's date sat among the first split's own fields although
  one date covers the whole transaction and is written to every split
- A recurring transaction dated after the 10th of the month could not be
  edited, whatever the edit was. Firefly checks a repetition's day as a number
  no greater than 10 when updating and not when creating, so these were
  creatable and then permanently read-only through the API, as were yearly
  rules and rules on the nth weekday, whose day is not a number at all. Firefly
  only rechecks a schedule the request carries one of, so a schedule nobody
  edited is no longer sent. When the day itself is what changed and Firefly
  still refuses it, the refusal now says why, that nothing was saved, and where
  the day can be changed instead
- A spend from an account in one currency to a payee could not be saved on an
  installation whose primary currency is another. Firefly gives every account a
  currency, filling one in for the payees and other counterparties that have
  none of their own, so a euro spend on a krona installation read as a currency
  crossing and asked for a second amount. Refusing to give one blocked the save
  before it left the app, and giving one would have written a second currency
  onto a transaction with a single currency
- A refused write reported itself as a network error though Firefly had
  answered, and the recurring transaction form raised it through a SnackBar,
  which draws inside the page underneath the form that caused it. Firefly also
  repeats one sentence across every field it might apply to, so a single
  unresolved account arrived four times over in one line. Each distinct
  sentence is said once now. The empty foreign amount field also complained in
  the same words as an empty main amount, which read as though the amount
  already typed was the one refused

### Changed

- The name is spelled FireRaccoon. It had shipped as FireRacoon in the package
  names, file paths, bundle identifiers, environment variables, stored
  preference keys and the OAuth callback scheme. Nothing keeps working under the
  old spelling, so upgrading is not a drop-in
- Bundle identifiers are `com.fireraccoon` and `com.fireraccoon.app`. macOS, iOS
  and Android read that as a different application, so an existing install will
  not upgrade in place and the secure storage written under the old identifier
  is not visible to the new one
- The OAuth redirect is `fireraccoon://oauth-callback`. Update the redirect URI
  on the Firefly III OAuth client before signing in again, or the callback is
  refused
- Three Firefly III preference keys were renamed: the people config, the account
  classifications and the side menu layout. Values saved under the old keys are
  no longer read and those settings start from their defaults
- Settings backups exported by an earlier version carry the old app marker and
  are refused on import
- `FIRERACCOON_MODE`, `FIRERACCOON_URL`, `FIRERACCOON_API_KEY` and
  `FIRERACCOON_PORT` replace their old names, as do the `x-fireraccoon-session`
  header and the `fireraccoon_session` cookie. Compose files and MCP client
  configs need the new spelling, and open browser sessions are signed out once
- The published image is `ghcr.io/<owner>/fireraccoon`, a new package rather
  than a new tag on the old one

## [0.1.12] - 2026-08-25

### Added

- A Refresh button on the accounts view and on the dashboard. It had only ever
  been on the transactions screen, and the providers keep their data for the
  whole session, so an edit made in Firefly itself could not be picked up
  anywhere else short of relaunching. Pull-to-refresh does wrap every page, but
  it wants an overscroll from the top of a scrollable, which a trackpad makes
  close to undiscoverable

### Fixed

- A connection test that failed said only that it failed, which is the least
  useful thing to say while somebody is typing an address: a wrong URL, a
  rejected token and an unreachable host all look the same from outside. It
  names which of five it was. A refused insecure address is one of those
  reasons now rather than an exception thrown out of a button handler that does
  not catch it, so the one failure a person can fix on the spot no longer
  breaks the dialog
- A transfer between accounts in different currencies showed the amount that
  left the source where it should have shown the amount that arrived. Firefly
  states `amount` in the source account's currency and `foreign_amount` in the
  destination's, and every signing path read `amount` for both ends, so an
  account read from the receiving side reported the sending side's figure
  against its own symbol, wrong by whatever the rate happened to be
- Test fixtures carried account names, account ids, a journal id and amounts
  copied out of the ledger they were found in, one of them with a comment
  saying so. They use neutral values now, and the commits that introduced them
  were rewritten on `dev`, which leaves every tag and `main` untouched
- 0.1.11 gave the suites a seam to avoid production key-derivation cost, but it
  only reached code calling `hashPassword` directly. `PeopleNotifier` hashes
  inside itself, so every test that set a password still derived at 600k
  rounds, three times over in a test that adds a person, changes the password
  and logs back in. It read as flakiness, then timed a test out and blamed a
  disposed `Ref` the teardown had caused. The notifier takes the count now and
  the suite went from fourteen and a half minutes with a failure to eleven and
  a third green

### Removed

- The two HTML design prototypes. They had shipped a sample account list naming
  real banks since the first public release, and nothing in the build read them.
  `docs/design-spec.md` and `docs/architecture.md` say how to take them back out
  of the 0.1.2 tag, where the names do remain: purging those would mean
  rewriting every commit from the initial release forward and breaking every
  tag, to undo an exposure that is already public

## [0.1.11] - 2026-08-24

A security and data-safety release, from an audit of the secret store, the
server-mode API and the cryptography around passwords and backups.

### Fixed

- Disconnect deleted the server URL and the personal access token from the
  keychain the moment it was tapped. Nothing else holds a copy of the token, so
  one stray tap ended the connection for good. It asks first now, the same way
  every other irreversible action here asks
- Every secret lives in one keychain item, and a write rewrites the whole item,
  so two writes at once each started from their own copy and the later one
  discarded the other's key. Five concurrent writes left one key and lost four.
  A write also treated an item it could not read as an item holding nothing, so
  one unparseable byte took every secret with it. Mutations now share one copy,
  and a write that cannot read what it is replacing fails rather than guessing
- Nothing limited attempts at a sign-in or at the data password. Five failures
  inside fifteen minutes now earn a refusal, counted per caller and name
  together. A sign-in also answered faster for a name nobody had than for a real
  one, which told a caller which accounts exist
- Password hashing ran at a sixth of the iteration count OWASP gives for
  PBKDF2-HMAC-SHA256, and could not be raised: a stored hash did not record what
  produced it, so moving the constant would have turned every existing password
  into a wrong one. A hash carries its own count now, verification uses it, and
  the count is six times what it was. The derivation no longer runs on the
  isolate that draws the window
- The logger was given no secrets to redact, and could not have been given the
  API token, which exists only once the keychain answers. It is registered now as
  soon as there is one. The helper that encodes a payload for logging returned it
  unredacted
- The Firefly proxy forwarded any path it was handed with the installation's own
  token attached, so anyone who could sign in could reach any address on the
  Firefly host carrying it. It is restricted to the API, and Firefly's own
  cookies are no longer passed on
- The server-mode API answered every origin on the web with a wildcard. Origins
  are named in `CORS_ALLOWED_ORIGINS` now, and the default is none, which is
  what a server that hosts its own web UI needs
- Whoever reached a fresh install first became its admin and inherited the
  bootstrapped Firefly token. Setup asks for the data password, which the
  operator has and an unattended port does not
- A split transaction with some legs reconciled and some not could not be moved:
  not finished, not undone, and not even selected. It behaves like any other row
- A settings backup was unsealed at whatever the current iteration count was
  rather than the one recorded in the file, so raising that count would have made
  every existing backup unopenable and looked like a forgotten passphrase
- The encrypted store believed any iteration count in its own header, including
  zero or one, and derived a weak key from it rather than refusing
- A session arriving in a header or a cookie was returned unchecked while a
  bearer was resolved, so the same helper answered two different questions

### Changed

- `flutter_secure_storage` moves to 11. Data written by version 10 is unaffected
- Test suites no longer pay production key-derivation cost. The backend suite
  went from nine and a half minutes to ten seconds

## [0.1.10] - 2026-08-23

### Added

- A transfer can exchange its two accounts from a button between them. Entering
  one the wrong way round meant clearing both fields and retyping them through
  the autocomplete. Only a transfer offers it: exchanging the ends of a
  withdrawal would turn money spent into money earned

### Fixed

- A server URL aimed at a user interface host, or at a single sign-on front
  door, was reported as a working connection. The check looked only at the
  status code, and a login page answers 200, so a wrong address passed and every
  request after it failed on HTML with "FormatException: Unexpected character
  (at character 1)". The connection test now requires Firefly's own `about`
  payload, and a response that is a page is refused where it arrives, naming the
  address to check
- Reads that left one end of a date window open asked for dates Firefly refuses.
  It validates both ends against 32-bit time, the start after 1970-01-02 and the
  end before 2038-01-17, and the placeholders sat at 1900 and 2200 with the
  account panel reaching fifty years ahead. The refusal is not treated as an
  error on that path but as an empty page, so an account with a full history and
  months of write-ahead recurrences could read as one holding nothing
- A keychain that could not be read was reported as a server that had never been
  configured, so the app asked for credentials it already had and never looked
  at the keychain again until a relaunch. An unreadable read now says so, the
  read cannot hang forever, screens wait for it rather than erroring through it,
  and the connection poll reads again so unlocking recovers on its own

## [0.1.9] - 2026-08-23

### Added

- The accounts view reads a balance at any date you pick, refreshes on a button,
  and keeps the rows the ledger already holds for days that have not happened
  yet in their own collapsed block
- A forecast balance can be read for any day, not only the dates a projection
  marks
- The projection offers only open accounts, and accepts one typed in
- An account reports the account number and the IBAN. `find_account` matches on
  both and `update_account` writes them, so an identifier could be set and
  matched but never read back
- An empty string, or an empty list for `tags`, now removes a value over MCP.
  `notes`, category, budget, bill, piggy bank and tags could be set and never
  taken away: an update omits what it was not given, which made an empty value
  indistinguishable from an absent one

### Fixed

- A transaction reconciled in the app came back unreconciled on the next read.
  An unrelated edit dropped the flag it had not been asked to change
- An account shared with someone showed the share of its balance where it should
  have shown the balance. Only net worth and debt count a share
- `duplicate_transaction` produced a payload Firefly refused for every
  cross-currency transfer, because the foreign amount was never carried. A
  changed amount with no new rate is now refused rather than written wrong
- `match_statement` stopped reading at 1000 rows, reporting everything past the
  cap as missing. Its fetch is also padded at both ends by the near-date
  tolerance, so a row written a day either side of the statement still pairs
- A statement row converted into the account's currency never paired with the
  leg that recorded it
- An account's transactions endpoint answers a range carrying only one bound
  with nothing at all, so "everything before this date" came back empty rather
  than answering the question
- Two transaction lists wrote to themselves after disposal, which surfaced only
  as an unrelated test failing in a full run
- A transaction row narrower than about 390 logical pixels pushed its actions
  out of view, leaving nothing to edit it by. The amount moves to a second line
  instead, and the actions stay at every width
- An upcoming month could not be told apart from the month it repeats
- The keychain is asked once a launch rather than once a secret
- A release publishes the targets that built instead of none of them

### Changed

- The test gate allows three times the default per-test timeout. Password
  handling derives a key per call, 100k PBKDF2 rounds of pure Dart at close to
  two seconds each, and a test doing several of those under coverage
  instrumentation failed on machine load rather than on what it asserts

## [0.1.8] - 2026-08-21

### Added

- Bank statement import over MCP: `find_account` resolves raw bank text to an
  account, matching on account number and IBAN before any name tier and
  returning ranked candidates with the reason each matched. The identifier it
  matched on is never returned, only a last-four hint
- `match_statement` pairs statement rows against recorded split legs, reports
  near matches where a charge written ahead from an estimate drifted from the
  real one, and returns the arithmetic that proves each classification. Its
  tolerances are fixed constants, echoed in every response
- `get_capabilities` reports the person behind the presented key
- `get_recurrences` returns the lines each rule creates: amount, both accounts,
  category, budget, bill and tags. A ledger with one standing transfer per
  person previously offered nothing but identical titles
- `create_transaction` and `duplicate_transaction` accept `splits`, and
  `get_transaction` returns the legs of a group, so a loan payment or a card
  bill can be read and written back whole
- `find_incomplete_transactions`, and a Missing information filter in the
  transactions list, for rows lacking a description, category, budget, tags,
  payee, notes or piggy bank
- `export_firefly_data` and a Back up Firefly data action in Settings: a
  versioned JSON snapshot of every entity the API exposes, for taking before a
  bulk change
- Future transactions are grouped by month, each month carrying the balance
  expected once it closes
- The account balance in the transactions header reads any date, not just today
- Initial open-source release preparation: LICENSE, contributing docs, CI fixes
- Roboto Slab (Apache 2.0) replaces proprietary Rockwell for numeric typography

### Fixed

- An account line printed by a bank resolved to nothing when no ledger account
  carried an identifier. Passing the account number, the strongest signal
  `find_account` has, made the answer strictly worse than passing the label
  alone
- `duplicate_transaction` flattened a split group to its first leg, so copying a
  three-leg mortgage created one leg of the first leg's amount after reporting
  the transaction as the full sum
- A statement covering a single day could not be reconciled: the window
  converted to `start == end`, which Firefly refuses outright
- A recurring rule dated after the 10th of the month could not be edited. The
  update payload omitted the transaction type, so Firefly validated every
  update as a withdrawal
- Future transactions sorted the opposite way to every other group, reversing
  the list where that block began

### Changed

- `update_account` exposes the fields the engine always accepted: identifiers,
  notes, role, currency, liability terms, and balances. Giving a payee an account
  number is what makes the next import a lookup instead of a name guess
- Environment template renamed to `.env.example` (matches CI and docs)
- Test fixtures no longer carry real ledger account names, a household member's
  first name or a residential street name

## [1.0.0] - TBD

First public release. See [README](README.md) for feature overview.
