// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract MedicalCenter {
   
    struct Patient {
        uint256 patientId;
        string name;
        address doctorAddress;
        uint256 visitCount;
    }

    struct Measurement {
        uint256 systolic;
        uint256 diastolic;
        uint256 timestamp;
        string category;
    }

    mapping(uint256 => Patient) private patients;
    mapping(uint256 => Measurement[]) private measurements;

    event PatientRegistered(uint256 patientId, string name, address doctorAddress);
    event MeasurementRecorded(uint256 patientId, uint256 systolic, uint256 diastolic, string category);
    

    modifier onlyPatientDoctor(uint256 patientId) {
        require(patients[patientId].doctorAddress == msg.sender, "Not authorized doctor");
        _;
    }

    function registerPatient(uint256 patientId, string memory name) external {
        require(patients[patientId].doctorAddress == address(0), "Patient already registered");
        
        patients[patientId] = Patient({
            patientId: patientId,
            name: name,
            doctorAddress: msg.sender,
            visitCount: 0
        });

        emit PatientRegistered(patientId, name, msg.sender);
    }

    function recordMeasurement(uint256 patientId, uint256 systolic, uint256 diastolic) 
    external onlyPatientDoctor(patientId) {
    
    require(patients[patientId].doctorAddress != address(0), "Patient not found");
    require(systolic > 0 && diastolic > 0, "Invalid pressure values");

    string memory category = evaluatePressure(systolic, diastolic);

    measurements[patientId].push(Measurement({
        systolic: systolic,
        diastolic: diastolic,
        timestamp: block.timestamp,
        category: category
    }));

    patients[patientId].visitCount++;

    emit MeasurementRecorded(patientId, systolic, diastolic, category);
}
function evaluatePressure(uint256 systolic, uint256 diastolic) 
    private pure returns (string memory) {
    
    if (systolic < 120 && diastolic < 80) {
        return "Normal";
    } else if (systolic <= 129 && diastolic < 80) {
        return "Elevated";
    } else if (systolic <= 139 || diastolic <= 89) {
        return "Hypertension Stage 1";
    } else {
        return "Hypertension Stage 2";
    }
}

function getPatient(uint256 patientId) 
    external view returns (uint256, string memory, address, uint256) {
    
    require(patients[patientId].doctorAddress != address(0), "Patient not found");
    
    Patient memory p = patients[patientId];
    return (p.patientId, p.name, p.doctorAddress, p.visitCount);
}


function getVisitCount(uint256 patientId) 
    external view returns (uint256) {
    
    require(patients[patientId].doctorAddress != address(0), "Patient not found");
    return patients[patientId].visitCount;
}


function getMeasurements(uint256 patientId) 
    external view returns (Measurement[] memory) {
    
    require(patients[patientId].doctorAddress != address(0), "Patient not found");
    return measurements[patientId];
}


function getLastMeasurement(uint256 patientId) 
    external view returns (uint256, uint256, uint256, string memory) {
    
    require(patients[patientId].doctorAddress != address(0), "Patient not found");
    require(measurements[patientId].length > 0, "No measurements found");
    
    Measurement memory m = measurements[patientId][measurements[patientId].length - 1];
    return (m.systolic, m.diastolic, m.timestamp, m.category);
}
}
