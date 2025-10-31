// const jwt = require("jsonwebtoken");
// const auth = async (req, res, next) => {
//   try {
//       const headers = req.headers || {};
//       const JWT_SECRET = "ilovewebdev"

//       // CHECK 1: First, try to get the token from the 'Authorization' header (Bearer token)
//       let token = null;
//       const authHeader = headers.Authorization || headers.authorization;
//       if (authHeader && authHeader.startsWith("Bearer ")) {
//         token = authHeader.split(" ")[1];
//       }

//       // CHECK 2: If not found in Authorization, try the 'x-auth-token' header
//       if (!token) {
//         token = headers['x-auth-token'];
//       }

//       // CHECK 3: If no token is found in either header, return error
//       if (!token) {
//         return res.status(401).json({ message: "Missing or invalid token" })
//       }

//       console.log("Token", token);
//       const decoded = jwt.verify(token, JWT_SECRET);
//       req.userId = decoded.id;
//       next();

//     } catch (err) {
//           console.error("Error in auth middleware:", err);
//           return res.status(401).json({ message: "Missing or invalid token" }); // Send 401 on verification failure
//         }
// };
// module.exports = auth;


const jwt = require("jsonwebtoken");
const auth = async (req, res, next) => {
  try {
      const headers = req.headers || {};
      const authHeader = headers.Authorization || headers.authorization;
      const JWT_SECRET = "ilovewebdev"
      if (!authHeader || !authHeader.startsWith("Bearer ")) {
        return res.status(401).json({ message: "Missing or invalid token" })
      }
      const token = authHeader.split(" ")[1];
      console.log("Token", token);
      const decoded = jwt.verify(token, JWT_SECRET);
      req.userId = decoded.id;
      next();
     // return res.status(200).json({ message: `Hello, ${decoded.email}` });
    } catch (err) {
          console.error("Error creating help request:", err);
          return res.status(500).json({ err: err.message });
        }
};
module.exports = auth;