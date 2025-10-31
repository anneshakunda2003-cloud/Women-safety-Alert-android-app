// Add this at the VERY TOP of your index.js
const mongoose = require("mongoose");
const express = require("express");
const authRouter = require("./routes/auth")
const auth = require("./middleware/auth")
const helpRouter = require('./routes/help');
const notificationRouter = require("./routes/notification");
process.on('uncaughtException', (error) => {
  console.error('❌ UNCAUGHT EXCEPTION! Shutting down...', error);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('❌ UNHANDLED REJECTION at:', promise, 'reason:', reason);
  process.exit(1);
});
const PORT = process.env.PORT || 3000;
const app = express();
app.use(express.json());
app.use((req, res, next) => {
  console.log("📨 Incoming Request:", {
    method: req.method,
    url: req.url,
    headers: req.headers,
    body: req.body
  });
  next(); // Continue to the next middleware/route
});
app.use("/api", authRouter);
app.use("/api/help", helpRouter);
app.use("/api/notifications", notificationRouter);
const DB = "mongodb+srv://akash:c9wf1XJtfMQGed28@peak.zevgpea.mongodb.net/?retryWrites=true&w=majority&appName=peak"
mongoose.connect(DB)
    .then(()=>{
    console.log(`Connection Successful`);
    })
    .catch((e)=>{
     console.log(e);
    })
app.listen(PORT,"0.0.0.0", () =>{
console.log(`connected at port ${PORT}`);
});



