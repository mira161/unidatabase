const express = require("express");
const bodyParser = require("body-parser");
const oracledb = require("oracledb");
const path = require("path");

const app = express();
app.use(bodyParser.json());
app.use(express.static(__dirname));

app.post("/login", async (req, res) => {
  const { username, password } = req.body;

  try {
    // CONNECT USING THE LOGIN USERNAME + PASSWORD
    const connection = await oracledb.getConnection({
      user: username,
      password: password,
      connectString: "localhost:1521/XEPDB1"
    });

    // READ ROLES FOR THIS USER
    const roleResult = await connection.execute(`
      SELECT granted_role 
      FROM user_role_privs
    `);

    const roles = roleResult.rows.map(r => r[0]);

    let role = "Unknown";
    let viewQuery = null;

    // CHECK ROLES AND ASSIGN VIEW
    if (roles.includes("STUDENT_ROLE")) {
      role = "Student";
      viewQuery = "SELECT * FROM SYSTEM.student_courses_view";
    }
    else if (roles.includes("PROFESSOR_ROLE")) {
      role = "Professor";
      viewQuery = "SELECT * FROM SYSTEM.professor_courses_view";
    }
    else if (roles.includes("ADMIN_ROLE")) {
      role = "Admin";
      viewQuery = "SELECT * FROM SYSTEM.department_courses_view";
    }

    let rows = [];

    // IF THERE IS A VIEW FOR THIS ROLE, LOAD IT
    if (viewQuery) {
      const result = await connection.execute(viewQuery);
      rows = result.rows.map(r => {
        const obj = {};
        result.metaData.forEach((m, i) => obj[m.name] = r[i]);
        return obj;
      });
    }

    await connection.close();
    res.json({ success: true, role, rows });

  } catch (err) {
    res.json({ success: false, message: err.message });
  }
});

// START SERVER
app.listen(3000, () => {
  console.log("Server running on http://localhost:3000");
});
