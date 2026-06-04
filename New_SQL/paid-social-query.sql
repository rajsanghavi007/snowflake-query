/*
--------------------------------------------------------------------------------
1. Apply Students - Prospects, Inquiry and Started Applicant (HS grad 2026)
--------------------------------------------------------------------------------
*/
SELECT
    email,
    firstname,
    lastname,
    city,
    state,
    country,
    zipcode AS zip,
    mobile
FROM pdp_contacts.acs__contacts
WHERE eab_contact_type = 'Student'
  AND stu_funnel_stage_calc IN ('Prospect', 'Inquiry', 'Started Applicant')
  AND stu_hs_grad_year_calc = '2027'
  AND (is_deleted = FALSE OR is_deleted IS NULL);

/*
--------------------------------------------------------------------------------
2. Apply Parents - Prospects, Inquiry and Started Applicant (HS grad 2026)
--------------------------------------------------------------------------------
*/
SELECT
    email,
    firstname,
    lastname,
    city,
    state,
    country,
    zipcode AS zip,
    mobile
FROM pdp_contacts.acs__contacts
WHERE eab_contact_type = 'Parent/Guardian'
  AND stu_funnel_stage_calc IN ('Prospect', 'Inquiry', 'Started Applicant')
  AND stu_hs_grad_year_calc = '2027'
  AND (is_deleted = FALSE OR is_deleted IS NULL);



/*
--------------------------------------------------------------------------------
3. Cultivate Students - Prospects (HS grade between 9 and 11)
--------------------------------------------------------------------------------
*/
SELECT
    email,
    firstname,
    lastname,
    city,
    state,
    country,
    zipcode AS zip,
    mobile
FROM pdp_contacts.acs__contacts
WHERE eab_contact_type = 'Student'
  AND stu_funnel_stage_calc = 'Prospect'
  AND stu_hs_grade_level_calc > 8
  AND stu_hs_grade_level_calc < 12
  AND (is_deleted = FALSE OR is_deleted IS NULL);


/*
--------------------------------------------------------------------------------
4. Cultivate Parents - Prospects (HS grade between 9 and 11)
--------------------------------------------------------------------------------
*/
SELECT
    email,
    firstname,
    lastname,
    city,
    state,
    country,
    zipcode AS zip,
    mobile
FROM pdp_contacts.acs__contacts
WHERE eab_contact_type = 'Parent/Guardian'
  AND stu_funnel_stage_calc = 'Prospect'
  AND stu_hs_grade_level_calc > 8
  AND stu_hs_grade_level_calc < 12
  AND (is_deleted = FALSE OR is_deleted IS NULL);

/*
--------------------------------------------------------------------------------
5. Cultivate Students - Inquiries (HS grade between 9 and 11)
--------------------------------------------------------------------------------
*/
SELECT
    email,
    firstname,
    lastname,
    city,
    state,
    country,
    zipcode AS zip,
    mobile
FROM pdp_contacts.acs__contacts
WHERE eab_contact_type = 'Student'
  AND stu_funnel_stage_calc = 'Inquiry'
  AND stu_hs_grade_level_calc > 8
  AND stu_hs_grade_level_calc < 12
  AND (is_deleted = FALSE OR is_deleted IS NULL);

/*
--------------------------------------------------------------------------------
6. Cultivate Parents - Inquiries (HS grade between 9 and 11)
--------------------------------------------------------------------------------
*/
SELECT
    email,
    firstname,
    lastname,
    city,
    state,
    country,
    zipcode AS zip,
    mobile
FROM pdp_contacts.acs__contacts
WHERE eab_contact_type = 'Parent/Guardian'
  AND stu_funnel_stage_calc = 'Inquiry'
  AND stu_hs_grade_level_calc > 8
  AND stu_hs_grade_level_calc < 12
  AND (is_deleted = FALSE OR is_deleted IS NULL);

/*
--------------------------------------------------------------------------------
7. Transfer Students (Student type = Transfer) - Prospects, Inquiry and Started Applicant
--------------------------------------------------------------------------------
*/


SELECT
    email,
    firstname,
    lastname,
    city,
    state,
    country,
    zipcode AS zip,
    mobile
FROM pdp_contacts.acs__contacts
WHERE eab_contact_type = 'Student'
  AND stu_type_calc = 'Transfer'
  AND stu_funnel_stage_calc IN ('Prospect', 'Inquiry', 'Started Applicant')
  AND (is_deleted = FALSE OR is_deleted IS NULL);

/*
--------------------------------------------------------------------------------
8.  DSM/Yield Students - Uncommitted Admit , LATEST_YIELD_DSM_RESPONSE does not equal No
--------------------------------------------------------------------------------
*/

SELECT
    ac.email,
    ac.firstname,
    ac.lastname,
    ac.city,
    ac.state,
    ac.country,
    ac.zipcode AS zip,
    ac.mobile
FROM pdp_contacts.acs__contacts AS ac
LEFT JOIN (
    -- latest DSM / yield response per contact
    SELECT
        fs.acs_contact_id,
        fr.submission_answer_value AS latest_yield_dsm_response,
        fr.submission_date_submitted
    FROM pdp_contacts.acs__form_responses AS fr
    JOIN pdp_contacts.acs__form_submissions AS fs
        ON fr.submission_id = fs.submission_id
    WHERE fr.submission_field_name IN (
        'yield_sms_capture_answer', 
        'diq_response_probably',
        'diq_response_maybe',
        'diq_response_no',
        'diq_response_already_did',
        'diq_response_yes'
    )
    -- keep only the most recent submission per contact
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY fs.acs_contact_id
        ORDER BY fr.submission_date_submitted DESC
    ) = 1
) AS dr
    ON ac.acs_contact_id = dr.acs_contact_id
WHERE ac.eab_contact_type = 'Student'      
  AND ac.stu_funnel_stage_calc = 'Uncommitted Admit'
  AND ac.stu_hs_grad_year_calc = 2027
  AND (ac.is_deleted = FALSE OR ac.is_deleted IS NULL)
  AND (dr.latest_yield_dsm_response IS NULL        -- include no response
       OR dr.latest_yield_dsm_response != 'No');    -- exclude explicit 'No' responses
