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
  AND stu_hs_grad_year_calc = '2026'
  AND (is_deleted = FALSE OR is_deleted IS NULL);