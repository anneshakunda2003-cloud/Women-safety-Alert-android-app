// server/routes/notification.js
const express = require("express");
const auth = require("../middleware/auth");
const User = require("../models/user");

const notificationRouter = express.Router();

notificationRouter.get("/", auth, async (req, res) => {
  try {
    const user = await User.findById(req.user);
    if (!user) return res.status(404).json({ msg: "User not found" });

    res.json(user.notifications.reverse()); // latest first
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = notificationRouter;
