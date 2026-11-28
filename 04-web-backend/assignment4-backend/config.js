require("dotenv").config();

module.exports = {

  mongoURI:
    process.env.MONGO_URI ||
    "mongodb://localhost:27017/analytic_db",

  port: process.env.PORT || 3000,

  dbName: "analytic_db",

  collectionName: "measurements",

  corsOptions: {
    origin: "*",
    methods: ["GET", "POST", "PUT", "DELETE"],
    allowedHeaders: ["Content-Type", "Authorization"],
  },
};