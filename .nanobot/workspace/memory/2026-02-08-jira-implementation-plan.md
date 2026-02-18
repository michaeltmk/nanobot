### Jira Task: Implementation Plan for Fixing `sor_delta` and `sor_hist` Bug

#### Summary
Fix the logic in the `sor_delta` and `sor_hist` tables to ensure that `sys_last_upd_timestamp` and `source_filename` values are populated as expected for all operations (insert, update, delete). This resolves issues with untraceable deletions and unreliable delta processing.

---

### **Problem Statement**
The logic for determining deltas in the `sor_delta` table (and indirectly the `sor_hist` table) has the following issues:
1. **Deleted Records (`sys_update_strategy = 'D')**:
   - The `source_filename` is not populated, making it impossible to trace the source of the deletion.
   - The `sys_last_upd_timestamp` is copied from the original insert timestamp, instead of reflecting the actual deletion time.

---

### **Expected Behavior**
For all operations (Insert, Update, Delete):
1. **`sys_business_dttm_hkt`**: 
   - Should indicate when the record was first introduced (remains unchanged after the initial insert).
2. **`sys_last_upd_timestamp`**: 
   - Should reflect the most recent operation timestamp (insert, update, or delete).
3. **`source_filename`**: 
   - Should indicate the source file that triggered the operation (insert, update, or delete).

For deleted records (`sys_update_strategy = 'D'`):
- The `sys_last_upd_timestamp` should reflect the time of the deletion.
- The `source_filename` should indicate the file or process responsible for the deletion.

---

### **Implementation Plan**

#### **1. Analyze the Existing Code**
1. **Locate the Delta Logic**:
   - Navigate to `glue/ingestion/sor.py` in the repository.
   - Identify the functions or code blocks responsible for:
     - Populating the `sor_delta` table (likely `transform_bau_delta`).
     - Propagating data from `sor_delta` to `sor_hist` (likely `write_history_table`).

2. **Focus Areas**:
   - How `sys_last_upd_timestamp` is assigned for inserts, updates, and deletes.
   - How `source_filename` is populated for each operation.
   - The specific logic for handling deleted records (`sys_update_strategy = 'D'`).

---

#### **2. Design the Fix**
1. **Insert Operation**:
   - **`sys_business_dttm_hkt`:**
     - Set to the current timestamp when the record is first introduced.
   - **`sys_last_upd_timestamp`:**
     - Set to the same value as `sys_business_dttm_hkt` for new inserts.
   - **`source_filename`:**
     - Populate with the name of the source file responsible for the insert.

2. **Update Operation**:
   - **`sys_business_dttm_hkt`:**
     - Retain the original value (unchanged).
   - **`sys_last_upd_timestamp`:**
     - Update to the current timestamp for the update operation.
   - **`source_filename`:**
     - Update with the name of the source file that triggered the update.

3. **Delete Operation**:
   - **`sys_business_dttm_hkt`:**
     - Retain the original value (unchanged).
   - **`sys_last_upd_timestamp`:**
     - Set to the current timestamp for the delete operation.
   - **`source_filename`:**
     - Populate with the name of the source file or process responsible for the deletion.

4. **Flexible Delta Support**:
   - Ensure `sys_update_strategy` and metadata fields (`sys_last_upd_timestamp`, `source_filename`) are consistent across operations.
   - Deleted records (`sys_update_strategy = 'D'`) must be fully populated for proper delta processing.

---

#### **3. Update the Code**
1. **Modify `transform_bau_delta`**:
   - Add logic to populate `source_filename` and `sys_last_upd_timestamp` for deleted records:
     ```python
     df_delete = df_full.join(
         df_full.select(business_key)
         .subtract(df_bau.select(business_key))
         .withColumn('sys_update_strategy', F.lit('D')),
         business_key, 'inner'
     ).distinct()
     .withColumn('sys_last_upd_timestamp', F.lit(datetime.now()))  # Set current timestamp
     .withColumn('source_filename', F.lit(source_file_name))  # Set source file name
     ```

2. **Modify `write_delta_table` and `write_history_table`**:
   - Ensure these functions propagate the updated `sys_last_upd_timestamp` and `source_filename` for all records (including deletes).

3. **Refactor Common Logic**:
   - If similar logic exists for inserts, updates, and deletes, refactor it into a shared function to reduce duplication.

---

#### **4. Test the Fix**
1. **Unit Tests**:
   - Create test cases for insert, update, and delete operations.
   - Verify that `sys_business_dttm_hkt`, `sys_last_upd_timestamp`, and `source_filename` are populated correctly for all operations.

2. **Integration Tests**:
   - Run the entire pipeline to validate that:
     - `sor_delta` contains correct metadata for all operations.
     - `sor_hist` accurately reflects the data in `sor_delta`.

3. **Regression Tests**:
   - Ensure no regressions in existing functionality.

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