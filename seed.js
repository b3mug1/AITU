const mongoose = require("mongoose");
const config = require("./config");
const Measurement = require("./models/Measurement");

function generateSampleData(numDays = 30, recordsPerDay = 24) {
  const data = [];
  const now = new Date();

  for (let day = numDays; day >= 0; day--) {
    for (let hour = 0; hour < recordsPerDay; hour++) {
      const timestamp = new Date(now);
      timestamp.setDate(timestamp.getDate() - day);
      timestamp.setHours(hour, 0, 0, 0);

      const field1 =
        22 +
        Math.sin((hour / 24) * Math.PI * 2) * 4 +
        (Math.random() - 0.5) * 2;

      const field2 =
        60 -
        Math.sin((hour / 24) * Math.PI * 2) * 10 +
        (Math.random() - 0.5) * 5;

      const field3 =
        500 +
        Math.sin((hour / 12) * Math.PI) * 100 +
        (Math.random() - 0.5) * 50;

      data.push({
        timestamp,
        field1: parseFloat(field1.toFixed(2)),
        field2: parseFloat(field2.toFixed(2)),
        field3: parseFloat(field3.toFixed(2)),
      });
    }
  }

  return data;
}

async function seedDatabase() {
  try {
    console.log("Starting database seeding...\n");

    await mongoose.connect(config.mongoURI);
    console.log("✓ Connected to MongoDB");

    const deleteResult = await Measurement.deleteMany({});
    console.log(`✓ Cleared ${deleteResult.deletedCount} existing records`);

    console.log("\nGenerating sample data...");
    const sampleData = generateSampleData(30, 24); 
    console.log(`✓ Generated ${sampleData.length} records`);

    console.log("\nInserting data into MongoDB...");
    const insertResult = await Measurement.insertMany(sampleData);
    console.log(`✓ Successfully inserted ${insertResult.length} records`);

    console.log("\n Database Statistics:");
    const count = await Measurement.countDocuments();
    console.log(`   Total records: ${count}`);

    const oldestRecord = await Measurement.findOne()
      .sort({ timestamp: 1 })
      .lean();
    const newestRecord = await Measurement.findOne()
      .sort({ timestamp: -1 })
      .lean();

    if (oldestRecord && newestRecord) {
      console.log(
        `   Date range: ${oldestRecord.timestamp.toISOString().split("T")[0]} to ${newestRecord.timestamp.toISOString().split("T")[0]}`,
      );
    }

    const stats = await Measurement.aggregate([
      {
        $group: {
          _id: null,
          avgField1: { $avg: "$field1" },
          avgField2: { $avg: "$field2" },
          avgField3: { $avg: "$field3" },
        },
      },
    ]);

    if (stats.length > 0) {
      console.log("\n📊 Average values:");
      console.log(
        `   field1 (Temperature): ${stats[0].avgField1.toFixed(2)}°C`,
      );
      console.log(`   field2 (Humidity): ${stats[0].avgField2.toFixed(2)}%`);
      console.log(`   field3 (CO2): ${stats[0].avgField3.toFixed(2)} ppm`);
    }

    console.log("\nDatabase seeding completed successfully!\n");
  } catch (error) {
    console.error("\nError seeding database:", error.message);
    console.error(error);
  } finally {

    await mongoose.connection.close();
    console.log("✓ MongoDB connection closed\n");
    process.exit(0);
  }
}

seedDatabase();