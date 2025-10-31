const express = require("express");
const bcryptjs = require("bcryptjs");
const User = require("../models/user");
const authRouter = express.Router();
const jwt = require("jsonwebtoken");
const auth = require("../middleware/auth");
const HelpRequest = require("../models/helpRequest");
//Sign Up
authRouter.post('/signup',async (req,res)=>{
try{
    const { name , email, password } = req.body;

    const existingUser = await User.findOne({ email : email });
    if(existingUser){
        return res
            .status(400)
            .json({msg:"User with same email already exists!!"});
    }
    const hashedPassword = await bcryptjs.hash(password, 8);
    let user = new User({
        email : email,
        password : hashedPassword,
        name : name,
    })

    user = await user.save();
     // Generate JWT token
    const token = jwt.sign({ id: user._id }, "passwordKey"); // "passwordKey" → use env var in production
   // Send back user + token
    res.json({ user, token });
    }catch(e){
       return res
               .status(500)
               .json({error : e.message});
    }
});
//Sign In
authRouter.post("/signin", async (req, res) =>{
const JWT_SECRET = "ilovewebdev";
  try {
    const { email, password } = req.body;
    // 1. Find the user by email
    const user = await User.findOne({ email: email });
    if (!user) {
      return res.status(404).json({ msg: "User not found" });
    }
    // 2. Compare against the user's actual stored hash (NOT a hardcoded one)
    const isMatch = bcryptjs.compareSync(password, user.password);
    if (!isMatch) {
      return res.status(403).json({ msg: "Incorrect password." });
    }
    // 3. Create token payload and sign
    const payload = { 
      id: user._id, 
      email: user.email,
      exp: Math.floor(Date.now() / 1000) + (60 * 60) 
    };
    
    const token = jwt.sign(payload, JWT_SECRET);
    
    return res.status(200).json({ token, user: { id: user._id, name: user.name, email: user.email } });

  } catch (err) {
    return res.status(400).json({ error: err.message });
  }
});
authRouter.post("/tokenIsValid", async (req, res) => {
 try {
  // 1. Get token from header (using the 'Authorization' format your middleware expects)
    const authHeader = req.header('Authorization');
    let token = null;

    if (authHeader && authHeader.startsWith('Bearer ')) {
      token = authHeader.split(' ')[1];
    } else {
      // Also check the 'x-auth-token' header for backwards compatibility
      token = req.header('x-auth-token');
    }

    // 2. If no token, it's invalid
    if (!token) {
      return res.json({ isValid: false, message: "No token provided" });
    }

    // 3. Verify the token
    const decoded = jwt.verify(token, "ilovewebdev");
    
    // 4. Check if user still exists
    const user = await User.findById(decoded.id);
    if (!user) {
      return res.json({ isValid: false, message: "User not found" });
    }

    // 5. Token is valid
    res.json({ isValid: true, user: user });

  } catch (error) {
    // Token is invalid or expired
    res.json({ isValid: false, message: "Token verification failed" });
  }
});
authRouter.get("/", auth, async (req,res) => {
    const user = await User.findById(req.user);
    res.json({...user._doc, token:req.token});
});
// Get all help requests
authRouter.post('/help', auth, async (req, res) => {
  try {
    const { description } = req.body;

    if (!description || description.trim() === '') {
      return res.status(400).json({ error: 'Description is required' });
    }

    const helpRequest = new HelpRequest({
      description: description.trim(),
      userId: req.user,
      status: 'pending',
      createdAt: new Date(),
    });

    await helpRequest.save();
    res.status(201).json(helpRequest);
  } catch (e) {
    console.error('Error creating help request:', e);
    res.status(500).json({ error: e.message });
  }
});

// Accept a help request
authRouter.put('/help/:id/accept', auth, async (req, res) => {
  try {
    const helpRequest = await HelpRequest.findByIdAndUpdate(
      req.params.id,
      { status: 'accepted', helperId: req.user },
      { new: true }
    );
    res.status(200).json(helpRequest);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Reject a help request
authRouter.delete('/help/:id', auth, async (req, res) => {
  try {
    await HelpRequest.findByIdAndDelete(req.params.id);
    res.status(200).json({ msg: 'Request deleted' });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});
module.exports = authRouter;



