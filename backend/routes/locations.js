const express = require('express');
const router = express.Router();
const { Division, District, Upazila } = require('../models/Location');

// GET all divisions
router.get('/divisions', async (req, res) => {
  try {
    const divisions = await Division.find().sort({ name: 1 });
    res.json(divisions);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET districts by division
router.get('/districts/:divisionId', async (req, res) => {
  try {
    const districts = await District.find({ division_id: req.params.divisionId }).sort({ name: 1 });
    res.json(districts);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET all districts
router.get('/districts', async (req, res) => {
  try {
    const districts = await District.find().sort({ name: 1 });
    res.json(districts);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET upazilas by district
router.get('/upazilas/:districtId', async (req, res) => {
  try {
    const upazilas = await Upazila.find({ district_id: req.params.districtId }).sort({ name: 1 });
    res.json(upazilas);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET all upazilas
router.get('/upazilas', async (req, res) => {
  try {
    const upazilas = await Upazila.find().sort({ name: 1 });
    res.json(upazilas);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET location by upazila ID (full hierarchy)
router.get('/full/:upazilaId', async (req, res) => {
  try {
    const upazila = await Upazila.findOne({ id: req.params.upazilaId });
    if (!upazila) {
      return res.status(404).json({ error: 'Upazila not found' });
    }

    const district = await District.findOne({ id: upazila.district_id });
    const division = await Division.findOne({ id: district.division_id });

    res.json({
      division: { id: division.id, name: division.name, bn_name: division.bn_name },
      district: { id: district.id, name: district.name, bn_name: district.bn_name },
      upazila: { id: upazila.id, name: upazila.name, bn_name: upazila.bn_name }
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET search locations (search across all levels)
router.get('/search', async (req, res) => {
  try {
    const query = req.query.q;
    if (!query || query.length < 2) {
      return res.json([]);
    }

    const regex = new RegExp(query, 'i');

    const [divisions, districts, upazilas] = await Promise.all([
      Division.find({ $or: [{ name: regex }, { bn_name: regex }] }).limit(5),
      District.find({ $or: [{ name: regex }, { bn_name: regex }] }).limit(10),
      Upazila.find({ $or: [{ name: regex }, { bn_name: regex }] }).limit(15)
    ]);

    const results = [
      ...divisions.map(d => ({ type: 'division', ...d.toObject() })),
      ...districts.map(d => ({ type: 'district', ...d.toObject() })),
      ...upazilas.map(u => ({ type: 'upazila', ...u.toObject() }))
    ];

    res.json(results);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
