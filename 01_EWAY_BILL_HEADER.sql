SELECT
        -- RA_CUSTOMER_TRX_ALL (Invoice Header)
       COALESCE( ra.ATTRIBUTE11,'NA') AS ATTRIBUTE11,
       COALESCE( ra.ATTRIBUTE12,'NA') AS ATTRIBUTE12,
        COALESCE( ra.ATTRIBUTE13,'NA') AS ATTRIBUTE13,
        COALESCE( ra.ATTRIBUTE14,'NA') AS ATTRIBUTE14,
        COALESCE( ra.ATTRIBUTE15,'NA') AS ATTRIBUTE15,
        ra.COMPLETE_FLAG,
        ra.DOCUMENT_STATUS_CODE,
        ra.TRX_NUMBER,
        ra.CUSTOMER_TRX_ID,
        rctta.TYPE AS TRX_CLASS,
        rctta.NAME AS TRX_TYPE,
        COALESCE((SELECT 1 FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE='EWAY_BILL_INTEGRATION' AND MEANING = rctta.NAME ),0) AS IS_TRX_EXIST,
        ra.CUST_TRX_TYPE_SEQ_ID,
        TO_CHAR(ra.TRX_DATE, 'DD/MM/YYYY') AS TRX_DATE,
        ra.INVOICE_CURRENCY_CODE,
        ra.DEFAULT_TAXATION_COUNTRY,
                (
            SELECT
                SUM(zx.TAX_AMT)
            FROM
                RA_CUSTOMER_TRX_LINES_ALL tax
                LEFT JOIN ZX_LINES zx ON tax.tax_line_id = zx.tax_line_id
            WHERE
                tax.CUSTOMER_TRX_ID = ra.CUSTOMER_TRX_ID
                AND tax.LINE_TYPE = 'TAX'
        ) AS TOTAL_TAX_AMT,
        (
            SELECT
                SUM(tax.TAXABLE_AMOUNT)
            FROM
                RA_CUSTOMER_TRX_LINES_ALL tax
                LEFT JOIN ZX_LINES zx ON tax.tax_line_id = zx.tax_line_id
            WHERE
                tax.CUSTOMER_TRX_ID = ra.CUSTOMER_TRX_ID
                AND tax.LINE_TYPE = 'TAX'
        ) AS TOTAL_AMT_WITHOUT_TAX,
        ((
            SELECT
                SUM(zx.TAX_AMT)
            FROM
                RA_CUSTOMER_TRX_LINES_ALL tax
                LEFT JOIN ZX_LINES zx ON tax.tax_line_id = zx.tax_line_id
            WHERE
                tax.CUSTOMER_TRX_ID = ra.CUSTOMER_TRX_ID
                AND tax.LINE_TYPE = 'TAX'
        ) +
        (
            SELECT
                SUM(tax.TAXABLE_AMOUNT)
            FROM
                RA_CUSTOMER_TRX_LINES_ALL tax
                LEFT JOIN ZX_LINES zx ON tax.tax_line_id = zx.tax_line_id
            WHERE
                tax.CUSTOMER_TRX_ID = ra.CUSTOMER_TRX_ID
                AND tax.LINE_TYPE = 'TAX'
        ) ) AS TOTAL_AMT,
        0 AS CGST_AMT,
        0 AS SGST_AMT,
        0 AS IGST_AMT,
       

        -- Cusomer Details (Bill-to Customer)
        hp.PARTY_NAME AS CUST_NAME,
        hp.PARTY_ID AS CUST_PARTY_ID,
        hp_loc.COUNTRY AS CUST_COUNTRY,
        hp_loc.CITY AS CUST_CITY,
        hp_loc.STATE CUST_STATE,  -- Modified CUST_STATE column
        hp_loc.POSTAL_CODE AS CUST_P_CODE,
        hp_loc.ADDRESS1 AS CUST_ADDR1, 
        hp_loc.ADDRESS2 AS CUST_ADDR2,
        acct_site.PARTY_SITE_ID AS CUST_SITE_ID,
        site_use.LOCATION as hp_location,
        hca.request_id AS hca_request_id,
        acct_site.request_id AS acct_site_request_id,
        hp_site.LOCATION_ID as CUST_LOCATION_ID,
        (select ZX_REGISTRATIONS.REGISTRATION_NUMBER 
        from 
        ZX_PARTY_TAX_PROFILE,
        ZX_REGISTRATIONS
        WHERE
        acct_site.PARTY_SITE_ID=ZX_PARTY_TAX_PROFILE.PARTY_ID 
        AND ZX_PARTY_TAX_PROFILE.PARTY_TAX_PROFILE_ID=ZX_REGISTRATIONS.PARTY_TAX_PROFILE_ID
        ) AS CUST_GSTIN,
        --supplier
        xlep.NAME AS SUP_NAME,
        hps.PARTY_ID AS SUP_PARTY_ID,
        hps_loc.COUNTRY AS SUP_COUNTRY,
        hps_loc.CITY AS SUP_CITY,
        hps_loc.STATE AS SUP_STATE,  -- Modified SUP_STATE column
        hps_loc.POSTAL_CODE AS SUP_P_CODE,
        hps_loc.ADDRESS1 AS SUP_ADDR1,
        hps_loc.ADDRESS2  AS SUP_ADDR2,
        zx_reg.REGISTRATION_NUMBER AS SUP_GSTIN,
        zx_reg.Legal_location_id,
        -- (SELECT REP_REGISTRATION_NUMBER FROM ZX_PARTY_TAX_PROFILE WHERE PARTY_ID = hps.PARTY_ID ) AS SUP_GSTIN,
        --transpoter detail
        ra.ATTRIBUTE1 AS SUB_SUPPLY_TYPE,
        ra.ATTRIBUTE2 AS TRANS_ID_GSTIN,
        ra.ATTRIBUTE3 AS TRANS_NAME,
        NULL AS TRANS_MODE,
        ra.ATTRIBUTE5 AS DISPATCH_PIN,
        ra.ATTRIBUTE6 AS SHIP_PIN,
        ra.ATTRIBUTE7 AS TRANS_DOC_NUMBER,
        ra.ATTRIBUTE8 AS TRANS_DOC_DATE,
        NULL AS VEH_NO,
        NULL AS VEH_TYPE,
         

       'Regular' AS TRANS_TYPE
    FROM
        RA_CUSTOMER_TRX_ALL ra,
        ra_cust_trx_types_all rctta,
        -- Get Customer via Site Use (Bill-to)
        HZ_CUST_SITE_USES_ALL site_use,-- site use code
        HZ_CUST_ACCT_SITES_ALL acct_site,
        HZ_CUST_ACCOUNTS hca,
        HZ_PARTIES hp,
        HZ_PARTY_SITES hp_site,
        HZ_LOCATIONS hp_loc,
        -- supplier
        XLE_ENTITY_PROFILES xlep ,
        HZ_PARTIES hps,
        ZX_REGISTRATIONS zx_reg,
        HZ_LOCATIONS hps_loc

        -- POZ_SUPPLIERS_PII psp
    WHERE
    -- customer
    ra.CUST_TRX_TYPE_SEQ_ID=rctta.CUST_TRX_TYPE_SEQ_ID
    AND ra.BILL_TO_SITE_USE_ID= site_use.SITE_USE_ID
    AND site_use.SITE_USE_CODE='BILL_TO'
    AND site_use.CUST_ACCT_SITE_ID = acct_site.CUST_ACCT_SITE_ID
    AND acct_site.CUST_ACCOUNT_ID = hca.CUST_ACCOUNT_ID
    AND acct_site.PARTY_SITE_ID = hp_site.PARTY_SITE_ID
    AND hp_site.LOCATION_ID = hp_loc.LOCATION_ID
    AND hca.PARTY_ID = hp.PARTY_ID
    AND ra.LEGAL_ENTITY_ID = xlep.LEGAL_ENTITY_ID
    --supplier
    
    AND xlep.party_id(+)=hps.party_id
    AND ra.FIRST_PTY_REG_ID=zx_reg.REGISTRATION_ID
    AND hps_loc.LOCATION_ID = zx_reg.LEGAL_LOCATION_ID
    -- AND ps.vendor_id(+)=psp.vendor_id
    AND ra.TRX_NUMBER IN (
            SELECT TRIM(REGEXP_SUBSTR(:P_TRX_NUMBERS, '[^,]+', 1, LEVEL))
            FROM DUAL
            CONNECT BY LEVEL <= REGEXP_COUNT(:P_TRX_NUMBERS, ',') + 1
        )