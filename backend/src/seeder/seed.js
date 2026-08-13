const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../../.env') });

require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const Flight = require('../models/flight.model');

const airports = {
  ISB: { code: 'ISB', city: 'Islamabad', country: 'Pakistan', airportName: 'Islamabad International', terminal: 'T1' },
  KHI: { code: 'KHI', city: 'Karachi', country: 'Pakistan', airportName: 'Jinnah International', terminal: 'M1' },
  LHE: { code: 'LHE', city: 'Lahore', country: 'Pakistan', airportName: 'Allama Iqbal International', terminal: 'T2' },
  DXB: { code: 'DXB', city: 'Dubai', country: 'UAE', airportName: 'Dubai International', terminal: 'T3' },
  DOH: { code: 'DOH', city: 'Doha', country: 'Qatar', airportName: 'Hamad International', terminal: 'T1' },
  IST: { code: 'IST', city: 'Istanbul', country: 'Turkey', airportName: 'Istanbul Airport', terminal: 'T1' },
  LHR: { code: 'LHR', city: 'London', country: 'United Kingdom', airportName: 'Heathrow', terminal: 'T4' },
  JED: { code: 'JED', city: 'Jeddah', country: 'Saudi Arabia', airportName: 'King Abdulaziz International', terminal: 'T1' },
};

const airlines = [
  { name: 'Pakistan International Airlines', code: 'PK', aircraft: 'Boeing 777-200' },
  { name: 'Emirates', code: 'EK', aircraft: 'Airbus A380-800' },
  { name: 'Qatar Airways', code: 'QR', aircraft: 'Boeing 787-9' },
  { name: 'Turkish Airlines', code: 'TK', aircraft: 'Airbus A330-300' },
  { name: 'AirBlue', code: 'PA', aircraft: 'Airbus A320' },
  { name: 'Saudia', code: 'SV', aircraft: 'Boeing 787-10' },
];

const routes = [
  ['ISB', 'DXB', 180], ['ISB', 'KHI', 110], ['ISB', 'LHE', 60],
  ['KHI', 'DXB', 150], ['KHI', 'DOH', 165], ['LHE', 'DXB', 170],
  ['ISB', 'IST', 340], ['ISB', 'LHR', 480], ['KHI', 'JED', 280],
  ['LHE', 'DOH', 200], ['DXB', 'ISB', 185], ['DXB', 'LHE', 175],
  ['LHE', 'KHI', 105], ['KHI', 'ISB', 115], ['DOH', 'ISB', 190],
];

const classes = ['economy', 'economy', 'economy', 'business', 'premium_economy'];
const rand = (min, max) => Math.floor(Math.random() * (max - min + 1)) + min;

const generateFlights = () => {
  const flights = [];

  // Aaj se agle 14 din
  for (let day = 0; day < 14; day++) {
    routes.forEach(([from, to, baseDuration]) => {
      const perDay = rand(2, 4);

      for (let i = 0; i < perDay; i++) {
        const airline = airlines[rand(0, airlines.length - 1)];
        const stops = Math.random() > 0.75 ? 1 : 0;
        const duration = baseDuration + (stops * rand(90, 150));

        const dep = new Date();
        dep.setDate(dep.getDate() + day);
        dep.setHours(rand(5, 22), [0, 15, 30, 45][rand(0, 3)], 0, 0);

        const arr = new Date(dep.getTime() + duration * 60000);
        const cabinClass = classes[rand(0, classes.length - 1)];

        let price = Math.round(baseDuration * rand(1.2, 2.5) + rand(60, 200));
        if (cabinClass === 'business') price = Math.round(price * 2.8);
        if (cabinClass === 'premium_economy') price = Math.round(price * 1.6);

        flights.push({
          airline: airline.name,
          airlineCode: airline.code,
          airlineLogo: `https://pics.avs.io/200/80/${airline.code}.png`,
          flightNumber: `${airline.code}-${rand(100, 999)}`,
          departure: airports[from],
          arrival: airports[to],
          departureTime: dep,
          arrivalTime: arr,
          duration,
          stops,
          stopDetails: stops ? [{ code: 'DXB', city: 'Dubai', layoverMinutes: rand(60, 180) }] : [],
          price,
          cabinClass,
          seatsAvailable: rand(5, 80),
          baggage: {
            cabin: cabinClass === 'business' ? '10 kg' : '7 kg',
            checkIn: cabinClass === 'business' ? '40 kg' : '25 kg',
          },
          refundable: Math.random() > 0.6,
          aircraft: airline.aircraft,
        });
      }
    });
  }

  return flights;
};

const importData = async () => {
  await connectDB();
  await Flight.deleteMany();
  const flights = generateFlights();
  await Flight.insertMany(flights);
  console.log(`✅ ${flights.length} flights inserted`);
  process.exit();
};

const destroyData = async () => {
  await connectDB();
  await Flight.deleteMany();
  console.log('🗑️  All flights deleted');
  process.exit();
};

process.argv[2] === '-d' ? destroyData() : importData();