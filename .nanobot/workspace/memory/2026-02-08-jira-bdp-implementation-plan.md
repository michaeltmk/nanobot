### Jira Ticket: Implementation Plan for Bug Fix

---

**Summary**: 
The logic used to determine the delta in the `sor_delta` tables (and indirectly the `sor_hist` tables) is not populating the `sys_last_upd_timestamp` and `source_filename` values as expected. This causes `sor_hist` to not clearly indicate when and by which `source_file` a record was deleted, making the delete untraceable for auditing purposes and unusable for delta processing.

---

### **Bug Description**

#### **Current Behavior**:
1. Deleted records (`sys_update_strategy = 'D'`):
   - Do not have a `source_filename` associated with them.
   - Copy the `sys_last_upd_timestamp` value from the original insert, which does not correspond to the time of the delete operation.

2. This makes deletes:
   - Untraceable for auditing purposes.
   - Unusable when `sor_hist` is used to process a flexible delta (e.g., a delta with a possible longer time range than the `sor_delta` table).

#### **Expected Behavior**:
1. Updated, Deleted, and Inserted records should include:
   - **`sys_business_dttm_hkt`**: When the record was first introduced.
   - **`sys_last_upd_timestamp`**: When the record was last altered.
   - **`source_filename`**: The file or process responsible for the operation.
2. For Deleted records:
   - **`sys_last_upd_timestamp`**: Reflect the actual time of the delete operation.
   - **`source_filename`**: Indicate the source file or process responsible for the delete.

#### **Impacted Tables**:
- `sor_delta`
- `sor_hist`

#### **Location of Logic**:
- The logic for populating the `sor_delta` and `sor_hist` tables can be found in the repository:
  https://github.com/cathay-pacific-airways/biccdlh-platform-minibatch-common-modules-cdk
  - File: `glue/ingestion/sor.py`

---

### **Implementation Plan**

#### **1. Analyze the Existing Code**
1. **Locate the Delta Logic**:
   - Open the `sor.py` file located at `glue/ingestion/sor.py` in the repository.
   - Identify the functions or code blocks responsible for:
     - Populating the `sor_delta` table.
     - Propagating data from `sor_delta` to `sor_hist`.

2. **Focus Areas**:
   - How `sys_last_upd_timestamp` is assigned for inserts, updates, and deletes.
   - How `source_filename` is populated for each operation.
   - The specific logic for handling deleted records (`sys_update_strategy = 'D'`).

---

#### **2. Design the Fix**
1. **Insert Operation**:
   - **`sys_business_dttm_hkt`:** Set to the current timestamp when the record is first introduced.
   - **`sys_last_upd_timestamp`:** Set to the same value as `sys_business_dttm_hkt` for new inserts.
   - **`source_filename`:** Populate with the name of the source file responsible for the insert.

2. **Update Operation**:
   - **`sys_business_dttm_hkt`:** Retain the original value (unchanged).
   - **`sys_last_upd_timestamp`:** Update to the current timestamp for the update operation.
   - **`source_filename`:** Update with the name of the source file that triggered the update.

3. **Delete Operation**:
   - **`sys_business_dttm_hkt`:** Retain the original value (unchanged).
   - **`sys_last_upd_timestamp`:** Set to the current timestamp for the delete operation.
   - **`source_filename`:** Populate with the name of the source file or process responsible for the deletion.

4. **Flexible Delta Support**:
   - Ensure `sys_update_strategy` and metadata fields (`sys_last_upd_timestamp`, `source_filename`) are consistent across operations.
   - Deleted records (`sys_update_strategy = 'D'`) must be fully populated for proper delta processing.

---

#### **3. Update the Code**
1. **Modify the Delta Logic (`sor.py`)**:
   - Update the logic for deleted records to populate `sys_last_upd_timestamp` and `source_filename`:
     ```python
     df_delete = df_full.join(
         df_full.select(business_key)
         .subtract(df_bau.select(business_key))
         .withColumn('sys_update_strategy', F.lit('D')),
         business_key,
         'inner'
     ).distinct()
     .withColumn('sys_last_upd_timestamp', F.lit(current_timestamp()))  # Set current timestamp
     .withColumn('source_filename', F.lit(source_file_name))  # Set source file name
     ```

2. **Ensure Consistent Metadata Handling**:
   - Refactor shared logic (e.g., assigning `sys_last_upd_timestamp` and `source_filename`) into reusable functions.

3. **Validate Propagation to `sor_hist`**:
   - Ensure the `write_history_table` function propagates the updated values from `sor_delta` to `sor_hist`.

---

#### **4. Test the Fix**
1. **Unit Tests**:
   - Test insert, update, and delete operations to verify:
     - `sys_business_dttm_hkt` reflects the correct timestamp for inserts.
     - `sys_last_upd_timestamp` reflects the most recent operation timestamp for all operations.
     - `source_filename` is populated correctly for all operations, including deletes.

2. **Integration Tests**:
   - Run the entire pipeline to validate the data flow and ensure correctness.

3. **Regression Tests**:
   - Test existing functionality to ensure no unintended side effects.

4. **Audit Tests**:
   - Verify that deleted records in `sor_hist` include accurate `sys_last_upd_timestamp` and `source_filename`.

---

#### **5. Deploy the Fix**
1. **Staging Deployment**:
   - Deploy the updated `sor.py` logic to the staging environment.
   - Validate the fix with real-world data.

2. **Production Deployment**:
   - Roll out the fix to production if staging tests are successful.

---

### **Success Criteria**
1. **Traceability**:
   - All records in `sor_delta` and `sor_hist` include:
     - `sys_business_dttm_hkt`: When the record was first introduced.
     - `sys_last_upd_timestamp`: When the record was last altered.
     - `source_filename`: The file or process responsible for the change.
2. **Delta Processing**:
   - Flexible deltas over longer time ranges function correctly with the updated metadata.
3. **Auditing**:
   - Deleted records are fully traceable.