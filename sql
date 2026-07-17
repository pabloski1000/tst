DECLARE @DayOffset INT = -1;
 
IF EXISTS
(
    SELECT 1
    FROM LOVISQL.Report.dbo.MCSYSTEM_EXTRA
    WHERE FUTURA_DB = DB_NAME()
      AND (
            FLAG_REGION = 'FLAG-US'
         OR FLAG_REGION = 'FLAG-ZA'
         OR FLAG_REGION = 'FLAG-FZ'
      )
)
BEGIN
    SET @DayOffset = -2;
END
ELSE
BEGIN
    SET @DayOffset = -1;
END;
 
SELECT
    LAG_FILIALE,
    LAG_REFNUMMER,
    LAG_BESTAND,
    CAST(
        CONVERT
        (
            VARCHAR(8),
            DATEADD
            (
                DAY,
                @DayOffset,
                DATEADD
                (
                    HOUR,
                    DATEDIFF(HOUR, GETUTCDATE(), GETDATE()),
                    CAST('2026-07-16T16:00:29.7020106Z' AS DATETIMEOFFSET)
                )
            ),
            112
        ) AS INT
    ) AS Inventory_date,
    LAG_LETZTEREINGANG,
    LAG_LETZTERVERKAUF,
    LAG_EK_GEWICHTET,
    LAG_CLOG_DATE,
    (
        SELECT MIN(SAD_DATUM)
        FROM dbo.V_STATADTA
        INNER JOIN dbo.V_STATAIDX
            ON SAD_ID = SAI_ID
        WHERE SAI_REFNUMMER = V_LAGER.LAG_REFNUMMER
          AND SAD_FILIALE = V_LAGER.LAG_FILIALE
          AND SAD_KENNUNG = 7
    ) AS First_Sale
FROM dbo.V_LAGER;
