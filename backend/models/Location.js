const mongoose = require('mongoose');

// Division Schema
const divisionSchema = new mongoose.Schema({
  id: { type: String, required: true, unique: true },
  name: { type: String, required: true },
  bn_name: { type: String, required: true }
});

// District Schema
const districtSchema = new mongoose.Schema({
  id: { type: String, required: true, unique: true },
  division_id: { type: String, required: true, index: true },
  name: { type: String, required: true },
  bn_name: { type: String, required: true },
  lat: String,
  lon: String
});

// Upazila Schema
const upazilaSchema = new mongoose.Schema({
  id: { type: String, required: true, unique: true },
  district_id: { type: String, required: true, index: true },
  name: { type: String, required: true },
  bn_name: { type: String, required: true }
});

const Division = mongoose.model('Division', divisionSchema);
const District = mongoose.model('District', districtSchema);
const Upazila = mongoose.model('Upazila', upazilaSchema);

module.exports = { Division, District, Upazila };
