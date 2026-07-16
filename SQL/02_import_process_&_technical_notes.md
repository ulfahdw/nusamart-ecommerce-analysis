# Import Process & Technical Notes

## Data Import Workflow

The cleaned CSV files were imported into MySQL using the **Table Data Import Wizard**.

During the import process, several columns containing missing values (`NaN`) could not be imported correctly because MySQL interpreted the string `'NaN'` as invalid for numeric and date data types.

### Solution

To ensure all records were imported successfully, the following workflow was applied:

1. Temporarily changed the affected columns from `DECIMAL` or `DATE` to `VARCHAR(50)`.
2. Imported the CSV files using the MySQL Table Data Import Wizard.
3. Disabled Safe Update Mode (`SET SQL_SAFE_UPDATES = 0`) to perform bulk updates.
4. Replaced `'NaN'` and empty strings (`''`) with SQL `NULL`.
5. Converted the columns back to their original data types using `ALTER TABLE`.
6. Re-enabled Safe Update Mode.

### Outcome

* Successfully imported all records without data loss.
* Preserved missing values as proper SQL `NULL`.
* Restored the database schema to the correct production data types.
* The dataset was successfully prepared for SQL analysis and business reporting.
