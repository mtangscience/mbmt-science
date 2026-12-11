SEATER  (offline seating chart maker)
=====================================

HOW TO OPEN
  Double-click "seating-chart-maker.html". It opens in your web browser (Chrome or Edge recommended).
  Keep "xlsx-reader.js" in the SAME folder. It reads Excel and CSV files.

IMPORTING STUDENTS (Roster & Import tab)
  - Excel (.xlsx, .xls), CSV or RTF files.
  - Seating chart files: names laid out in a grid. Each cell is a seat; empty columns are read as aisles.
    You can record the file as a past chart so students aren't put back in the same seats.
  - Roster files: a list with a "Name" / "Student Name" column, or "Last Name" + "First Name" columns.
  - You can also paste or type names.

PRIVACY
  - Works with no internet connection. Nothing is downloaded or uploaded.
  - The page has a built-in browser lock (Content-Security-Policy) that blocks it from contacting
    any website or server, even by accident.
  - Files are read on this computer by the included reader (SheetJS Community Edition 0.18.5,
    open source, Apache-2.0 license). RTF files are read by the page itself.
  - Rosters, seating history and keep-apart groups are saved only in this browser on this computer.
    Clearing browser data erases them, so use the Backup tab to export a backup file now and then.
    Treat backup files as student records: store them somewhere approved by your district.

FILES
  seating-chart-maker.html  - the app
  xlsx-reader.js            - offline Excel/CSV reader (about 0.9 MB)
  README.txt                - this file
