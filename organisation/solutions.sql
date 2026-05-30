Task 1
WITH RECURSIVE EmpTree AS (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID 
    FROM Employees 
    WHERE EmployeeID = 1
    UNION ALL
    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees e
    JOIN EmpTree et ON e.ManagerID = et.EmployeeID
)
SELECT 
    et.EmployeeID,
    et.Name AS EmployeeName,
    et.ManagerID,
    d.DepartmentName,
    r.RoleName,
    GROUP_CONCAT(DISTINCT p.ProjectName ORDER BY p.ProjectName SEPARATOR ', ') AS ProjectNames,
    GROUP_CONCAT(DISTINCT t.TaskName ORDER BY t.TaskName SEPARATOR ', ') AS TaskNames
FROM EmpTree et
LEFT JOIN Departments d ON et.DepartmentID = d.DepartmentID
LEFT JOIN Roles r ON et.RoleID = r.RoleID
LEFT JOIN Projects p ON et.DepartmentID = p.DepartmentID
LEFT JOIN Tasks t ON et.EmployeeID = t.AssignedTo
GROUP BY et.EmployeeID, et.Name, et.ManagerID, d.DepartmentName, r.RoleName
ORDER BY et.Name;

Task 2
WITH RECURSIVE EmpTree AS (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID 
    FROM Employees 
    WHERE EmployeeID = 1
    UNION ALL
    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees e
    JOIN EmpTree et ON e.ManagerID = et.EmployeeID
),
DirectSub AS (
    SELECT ManagerID, COUNT(*) AS cnt
    FROM Employees
    GROUP BY ManagerID
),
EmpTaskCnt AS (
    SELECT AssignedTo, COUNT(*) AS cnt
    FROM Tasks
    GROUP BY AssignedTo
)
SELECT 
    et.EmployeeID,
    et.Name AS EmployeeName,
    et.ManagerID,
    d.DepartmentName,
    r.RoleName,
    GROUP_CONCAT(DISTINCT p.ProjectName ORDER BY p.ProjectName SEPARATOR ', ') AS ProjectNames,
    GROUP_CONCAT(DISTINCT t.TaskName ORDER BY t.TaskName SEPARATOR ', ') AS TaskNames,
    COALESCE(tc.cnt, 0) AS TotalTasks,
    COALESCE(ds.cnt, 0) AS TotalSubordinates
FROM EmpTree et
LEFT JOIN Departments d ON et.DepartmentID = d.DepartmentID
LEFT JOIN Roles r ON et.RoleID = r.RoleID
LEFT JOIN Projects p ON et.DepartmentID = p.DepartmentID
LEFT JOIN Tasks t ON et.EmployeeID = t.AssignedTo
LEFT JOIN DirectSub ds ON et.EmployeeID = ds.ManagerID
LEFT JOIN EmpTaskCnt tc ON et.EmployeeID = tc.AssignedTo
GROUP BY et.EmployeeID, et.Name, et.ManagerID, d.DepartmentName, r.RoleName, tc.cnt, ds.cnt
ORDER BY et.Name;

Task 3
WITH RECURSIVE SubTree AS (
    SELECT EmployeeID AS ManagerID, EmployeeID AS SubID FROM Employees
    UNION ALL
    SELECT st.ManagerID, e.EmployeeID
    FROM SubTree st
    JOIN Employees e ON e.ManagerID = st.SubID
),
SubCounts AS (
    SELECT ManagerID, COUNT(*) - 1 AS TotalSubs
    FROM SubTree
    GROUP BY ManagerID
    HAVING COUNT(*) - 1 > 0
)
SELECT 
    e.EmployeeID,
    e.Name AS EmployeeName,
    e.ManagerID,
    d.DepartmentName,
    r.RoleName,
    GROUP_CONCAT(DISTINCT p.ProjectName ORDER BY p.ProjectName SEPARATOR ', ') AS ProjectNames,
    GROUP_CONCAT(DISTINCT t.TaskName ORDER BY t.TaskName SEPARATOR ', ') AS TaskNames,
    sc.TotalSubs AS TotalSubordinates
FROM Employees e
JOIN Roles r ON e.RoleID = r.RoleID
JOIN SubCounts sc ON e.EmployeeID = sc.ManagerID
JOIN Departments d ON e.DepartmentID = d.DepartmentID
LEFT JOIN Projects p ON e.DepartmentID = p.DepartmentID
LEFT JOIN Tasks t ON e.EmployeeID = t.AssignedTo
WHERE r.RoleName = 'Менеджер'
GROUP BY e.EmployeeID, e.Name, e.ManagerID, d.DepartmentName, r.RoleName, sc.TotalSubs
ORDER BY e.Name;