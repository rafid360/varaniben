const mongoose = require('mongoose');

const adSchema = new mongoose.Schema({
  // Owner info (from Firebase Auth)
  userId: {
    type: String,
    required: true,
    index: true
  },
  userPhone: {
    type: String,
    required: true
  },

  // Ad details
  title: {
    type: String,
    required: true,
    trim: true
  },
  description: {
    type: String,
    trim: true
  },
  price: {
    type: Number,
    required: true
  },

  // Location
  location: {
    area: { type: String, required: true },
    district: { type: String },
    division: { type: String }
  },

  // Property details
  propertyType: {
    type: String,
    enum: ['house', 'apartment', 'room', 'shop', 'office', 'land', 'other'],
    default: 'apartment'
  },
  bedrooms: Number,
  bathrooms: Number,
  size: Number, // in square feet

  // Images (Firebase Storage URLs)
  images: [{
    type: String
  }],

  // Status
  isActive: {
    type: Boolean,
    default: true
  },

  // Timestamps
  createdAt: {
    type: Date,
    default: Date.now
  },
  updatedAt: {
    type: Date,
    default: Date.now
  }
});

// Update timestamp on save
adSchema.pre('save', function(next) {
  this.updatedAt = Date.now();
  next();
});

// Index for search
adSchema.index({ title: 'text', description: 'text', 'location.area': 'text' });

module.exports = mongoose.model('Ad', adSchema);
