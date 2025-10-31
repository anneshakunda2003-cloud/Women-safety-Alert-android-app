const express = require("express");
const auth = require("../middleware/auth");
const HelpRequest = require("../models/helpRequest");
const User = require("../models/user");
const helpRouter = express.Router();
helpRouter.get("/", auth, async (req, res) => {
  try {
    const requests = await HelpRequest
      .find()
      .sort({ createdAt: -1 })
      .populate("userId", "name email");
    res.json(requests);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});


helpRouter.post("/createhelp", auth, async (req, res) => {
console.log("hiii")
    try {
    const { description, latitude, longitude } = req.body;
    console.log(req.body);

    if (!description || !description.trim()) {
      return res.status(400).json({ error: "Description is required" });
    }

    const newRequest = new HelpRequest({
      description: description.trim(),
      userId: req.userId,
      latitude,
      longitude,
      status: "pending",
    });
console.log(newRequest)
    await newRequest.save();
    res.status(201).json(newRequest);
 } catch (err) {
   res.status(500).json({ error: err.message });

  }

});


helpRouter.put("/:id/accept", auth, async (req, res) => {
  try {
    const request = await HelpRequest.findByIdAndUpdate(
      req.params.id,
      { status: "accepted", helperId: req.user },
      { new: true }
    );

    if (!request) return res.status(404).json({ msg: "Request not found" });
    res.json(request);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});
helpRouter.delete("/:id", auth, async (req, res) => {
  try {
    const request = await HelpRequest.findByIdAndDelete(req.params.id);
    if (!request) return res.status(404).json({ msg: "Request not found" });
    res.json({ msg: "Request deleted" });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update help request description
helpRouter.put("/:id", auth, async (req, res) => {
  try {
    const { description } = req.body;
    const request = await HelpRequest.findById(req.params.id);

    if (!request) return res.status(404).json({ msg: "Request not found" });

    // Allow only the owner to edit
    if (request.userId.toString() !== req.user) {
      return res.status(401).json({ msg: "Not authorized" });
    }

    request.description = description || request.description;
    await request.save();

    res.json(request);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});
helpRouter.get('/', auth, async (req, res) => {
  const userId = req.user._id;

  const helpRequests = await HelpRequest.find({
    $or: [
      { userId: userId },                     // Show user their own requests
      { status: 'pending' }                   // Show only pending requests to helpers
    ]
  }).populate('userId', 'name email');
  res.json(helpRequests);
});
module.exports = helpRouter;
