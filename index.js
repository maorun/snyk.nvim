const {
  CloudConfigFileTypes,
  issuesToLineNumbers,
} = require("@snyk/cloud-config-parser");
const { readFileSync } = require("fs");

console.log(
  issuesToLineNumbers(
    readFileSync(process.argv[2]).toString(),
    CloudConfigFileTypes.YAML,
    process.argv[3].split(".")
  )
);
