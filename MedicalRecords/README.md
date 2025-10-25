# MedicalRecords Smart Contract

A decentralized healthcare data management system built on Stacks blockchain, secured by Bitcoin's consensus mechanism.

## Overview

MedicalRecords provides a transparent, immutable patient record tracking solution that enables healthcare providers to manage patient care with complete privacy and security. Every condition update and care transfer is permanently recorded on the blockchain, ensuring data integrity and accountability throughout the patient's treatment journey.

## Features

- **Patient Admission**: Record patient admissions with identifiers and diagnosis codes
- **Condition Management**: Track patients through multiple care stages (Admitted, Treatment, Observation, Discharged)
- **Care Transfer**: Securely transfer patient care between physicians with complete audit trails
- **Practitioner Licensing**: Primary physicians can authorize licensed practitioners to access records
- **Complete Clinical Notes**: Every record maintains a full chronological log of all medical observations
- **Decentralized Trust**: All data is stored immutably on the Stacks blockchain

## Patient Condition Flow

```
CONDITION-ADMITTED (0) → CONDITION-TREATMENT (1) → CONDITION-OBSERVATION (2) → CONDITION-DISCHARGED (3)
```

## Core Functions

### Admit Patient
```clarity
(admit-patient (patient-identifier (string-ascii 100)) 
               (facility-name (string-ascii 100)) 
               (diagnosis-code (string-ascii 100)))
```
Creates a new patient record entry and returns the unique record ID.

### Update Condition
```clarity
(update-patient-condition (record-id uint) 
                          (new-condition uint) 
                          (department (string-ascii 100)) 
                          (observation (string-ascii 256)))
```
Updates a patient's medical condition. Only the attending physician or licensed practitioners can perform this action.

### Transfer Care
```clarity
(transfer-care (record-id uint) 
               (new-physician principal) 
               (department (string-ascii 100)) 
               (observation (string-ascii 256)))
```
Transfers patient care to a new physician and automatically sets condition to OBSERVATION for review.

### Practitioner Management
```clarity
(license-practitioner (practitioner principal))
(revoke-practitioner (practitioner principal))
```
Primary physicians can license or revoke practitioner permissions for accessing their patients' records.

## Read-Only Functions

- `get-medical-record`: Retrieve complete patient record information
- `get-clinical-note`: Fetch specific clinical note details
- `get-note-count`: Get total number of clinical notes for a record
- `is-practitioner-licensed`: Check if a practitioner is licensed by a primary physician

## Data Structure

### Medical Record
- `patient-identifier`: Unique patient identification hash
- `primary-physician`: Principal who admitted the patient
- `attending-physician`: Principal currently managing patient care
- `condition`: Current medical condition status (0-3)
- `admitted-at`: Block height when patient was admitted
- `last-updated`: Block height of last update
- `facility-name`: Name of medical facility
- `diagnosis-code`: ICD or medical diagnosis code

### Clinical Note
- `physician`: Principal who recorded the note
- `condition`: Patient condition at time of note
- `department`: Hospital department or specialty
- `timestamp`: Block height when note was recorded
- `observation`: Clinical observations and treatment notes

## Use Cases

- **Hospital Patient Management**: Track patient care from admission to discharge
- **Multi-Physician Coordination**: Coordinate care across multiple specialists
- **Emergency Care Transitions**: Transfer patient records between facilities
- **Medical Auditing**: Maintain immutable records for compliance and review
- **Research Data**: Aggregate anonymized patient data for medical research
- **Insurance Verification**: Provide blockchain-verified treatment records

## Error Codes

- `u100`: Deployer-only operation attempted by non-deployer
- `u101`: Medical record not found
- `u102`: Access denied - unauthorized healthcare provider
- `u103`: Record already exists
- `u104`: Invalid condition code provided

## Security & Privacy Features

- **HIPAA Consideration**: Patient identifiers should be cryptographic hashes, not PHI
- Permission verification for all record access
- Licensing system for multi-provider healthcare teams
- Immutable audit trail of all patient interactions
- Blockchain-secured data integrity

## Integration Examples

### For Hospitals
1. Admit patient with hashed identifier
2. License attending physicians and specialists
3. Track patient progress through treatment phases
4. Record discharge with final clinical notes

### For Physicians
1. Receive care transfer authorization
2. Update patient condition and add clinical notes
3. Coordinate with licensed practitioners
4. Transfer care to specialists when needed

### For Healthcare Networks
1. Enable cross-facility patient record sharing
2. Maintain consistent patient care documentation
3. Verify treatment histories for continuity of care
4. Facilitate emergency care with instant record access

## Important Privacy Notes

⚠️ **HIPAA Compliance**: This contract stores data on a public blockchain. Patient identifiers MUST be cryptographically hashed to protect patient privacy. Never store actual patient names, SSNs, or other personally identifiable health information (PHI) directly on-chain.

## Benefits

- **Interoperability**: Seamless patient record sharing across healthcare providers
- **Security**: Bitcoin-level security for sensitive medical data
- **Accountability**: Complete audit trail of all care decisions
- **Accessibility**: 24/7 access to patient records for authorized providers
- **Continuity**: Uninterrupted care transitions between providers
