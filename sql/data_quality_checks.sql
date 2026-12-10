/* DATA QUALITY CHECKS (MySQL)
   Table: machine_downtime, loaded from data/machine_downtime_clean.csv
   Cleaning and modelling are done in the notebooks; this script only checks the data. */

/* Row count */
SELECT COUNT(*) AS total_rows FROM machine_downtime;

/* Checking for duplicates */
SELECT COUNT(*) AS duplicate_groups FROM
(SELECT Date, Machine_ID, Hydraulic_Pressure_bar, Coolant_Pressure_bar, Air_System_Pressure_bar,
 Coolant_Temperature_C, Hydraulic_Oil_Temperature_C, Spindle_Bearing_Temperature_C,
 Spindle_Vibration_um, Tool_Vibration_um, Spindle_Speed_RPM, Voltage_V, Torque_Nm, Cutting_kN, Downtime,
 COUNT(*) AS n
 FROM machine_downtime
 GROUP BY Date, Machine_ID, Hydraulic_Pressure_bar, Coolant_Pressure_bar, Air_System_Pressure_bar,
 Coolant_Temperature_C, Hydraulic_Oil_Temperature_C, Spindle_Bearing_Temperature_C,
 Spindle_Vibration_um, Tool_Vibration_um, Spindle_Speed_RPM, Voltage_V, Torque_Nm, Cutting_kN, Downtime
 HAVING COUNT(*) > 1) AS dup;

/* Missing values per sensor */
SELECT
 SUM(Hydraulic_Pressure_bar IS NULL) AS hydraulic_pressure,
 SUM(Coolant_Pressure_bar IS NULL) AS coolant_pressure,
 SUM(Air_System_Pressure_bar IS NULL) AS air_pressure,
 SUM(Coolant_Temperature_C IS NULL) AS coolant_temp,
 SUM(Hydraulic_Oil_Temperature_C IS NULL) AS oil_temp,
 SUM(Spindle_Bearing_Temperature_C IS NULL) AS bearing_temp,
 SUM(Spindle_Vibration_um IS NULL) AS spindle_vibration,
 SUM(Tool_Vibration_um IS NULL) AS tool_vibration,
 SUM(Spindle_Speed_RPM IS NULL) AS spindle_speed,
 SUM(Voltage_V IS NULL) AS voltage,
 SUM(Torque_Nm IS NULL) AS torque,
 SUM(Cutting_kN IS NULL) AS cutting
FROM machine_downtime;

/* Failure rate by machine */
SELECT Machine_ID, COUNT(*) AS readings, ROUND(AVG(Downtime) * 100, 1) AS failure_rate_pct
FROM machine_downtime
GROUP BY Machine_ID
ORDER BY failure_rate_pct DESC;

/* Failure rate by hydraulic pressure band */
SELECT FLOOR(Hydraulic_Pressure_bar / 20) * 20 AS hp_band_start,
 COUNT(*) AS readings, ROUND(AVG(Downtime) * 100, 1) AS failure_rate_pct
FROM machine_downtime
WHERE Hydraulic_Pressure_bar IS NOT NULL
GROUP BY hp_band_start
ORDER BY hp_band_start;

/* How many readings Rule B would flag, and how many of them are failures */
SELECT COUNT(*) AS alerts, SUM(Downtime) AS failures_in_alerts,
 ROUND(AVG(Downtime) * 100, 1) AS precision_pct
FROM machine_downtime
WHERE (Hydraulic_Pressure_bar <= 100 AND Torque_Nm <= 31.6)
 OR (Hydraulic_Pressure_bar > 100 AND Torque_Nm <= 18);
