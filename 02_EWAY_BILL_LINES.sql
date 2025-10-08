    select
        tax.CUSTOMER_TRX_ID,
        zx.TAX AS TAX_NAME,
        zx.TAX_RATE_CODE,
        COALESCE(trx.QUANTITY_INVOICED, 1) AS QUANTITY_INVOICED,
        trx.UNIT_SELLING_PRICE,
        tax.TAXABLE_AMOUNT,
        zx.TAX_AMT as zx_tax_amt,
        trx.DESCRIPTION,
        tax.TAX_RATE,
        trx.TAX_CLASSIFICATION_CODE,
        tax.TAX_LINE_ID,
        trx.LINE_NUMBER,
        tax.EXTENDED_AMOUNT AS TAX_EXTENDED_AMOUNT,
        trx.EXTENDED_AMOUNT AS TRX_EXTENDED_AMOUNT,
        trx.REVENUE_AMOUNT,
        trx.LINE_RECOVERABLE,
        trx.TAX_RECOVERABLE,
        trx.TAX_EXEMPT_FLAG,
        trx.LINE_TYPE,
        COALESCE(trx.PRODUCT_TYPE,'') AS PRODUCT_TYPE,
        zx.TAX_TYPE_CODE,
        trx.LINE_TYPE AS TRX_LINE_TYPE,
        tax.LINE_TYPE AS TAX_LINE_TYPE,
        trx.PRODUCT_CATEGORY AS HSN_CODE,
        trx.UOM_CODE AS UOM_CODE,
        0 AS CGST_TAX_RATE,
        0 AS SGST_TAX_RATE,
        0 AS IGST_TAX_RATE,
        0 AS CGST_AMT,
        0 AS SGST_AMT,
        0 AS IGST_AMT
    from
        RA_CUSTOMER_TRX_LINES_ALL tax
        LEFT JOIN RA_CUSTOMER_TRX_LINES_ALL trx ON tax.LINK_TO_CUST_TRX_LINE_ID = trx.CUSTOMER_TRX_LINE_ID
        AND tax.CUSTOMER_TRX_ID = trx.CUSTOMER_TRX_ID
        LEFT JOIN ZX_LINES zx ON tax.tax_line_id = zx.tax_line_id
    where
        tax.CUSTOMER_TRX_ID = tax.CUSTOMER_TRX_ID
        AND tax.LINE_TYPE = 'TAX'