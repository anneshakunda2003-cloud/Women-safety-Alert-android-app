const mongoose = require('mongoose');

const helpRequestSchema = new mongoose.Schema({
  description: {
    type: String,
    required: true,
  },
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  // helperId: {
  //   type: mongoose.Schema.Types.ObjectId,
  //   ref: 'User'
  // },
  acceptedBy: {
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  name: String,
  email: String,
  latitude: Number,
  longitude: Number,
  acceptedAt: { type: Date, default: Date.now }
},

  status: {
    type: String,
    enum: ['pending', 'accepted', 'completed'],
    default: 'pending'
  },
  latitude: {
    type: Number,
  },
  longitude: {
    type: Number,
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
},
  { timestamps: true }
);

const HelpRequest = mongoose.model("HelpRequest", helpRequestSchema);
module.exports = HelpRequest;
