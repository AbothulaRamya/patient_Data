module MyModule::PatientDataManagement {
    use aptos_framework::signer;
    use std::string::String;
    use std::vector;

    /// Struct representing patient medical record
    struct PatientRecord has store, key {
        patient_id: u64,           // Unique patient identifier
        medical_data: String,      // Encrypted medical data hash
        authorized_doctors: vector<address>, // List of authorized doctors
        last_updated: u64,         // Timestamp of last update
    }

    /// Error codes
    const E_RECORD_NOT_FOUND: u64 = 1;
    const E_UNAUTHORIZED_ACCESS: u64 = 2;
    const E_RECORD_ALREADY_EXISTS: u64 = 3;

    /// Function to create a new patient record
    public fun create_patient_record(
        patient: &signer, 
        patient_id: u64, 
        medical_data: String,
        authorized_doctors: vector<address>
    ) {
        let patient_addr = signer::address_of(patient);
        
        // Check if record already exists
        assert!(!exists<PatientRecord>(patient_addr), E_RECORD_ALREADY_EXISTS);
        
        let record = PatientRecord {
            patient_id,
            medical_data,
            authorized_doctors,
            last_updated: 0, // In real implementation, use timestamp
        };
        
        move_to(patient, record);
    }

    /// Function to access patient record (only authorized doctors or patient)
    public fun access_patient_record(
        accessor: &signer, 
        patient_address: address
    ): (u64, String) acquires PatientRecord {
        let accessor_addr = signer::address_of(accessor);
        
        // Check if record exists
        assert!(exists<PatientRecord>(patient_address), E_RECORD_NOT_FOUND);
        
        let record = borrow_global<PatientRecord>(patient_address);
        
        // Check authorization: either patient themselves or authorized doctor
        assert!(
            accessor_addr == patient_address || 
            vector::contains(&record.authorized_doctors, &accessor_addr),
            E_UNAUTHORIZED_ACCESS
        );
        
        (record.patient_id, record.medical_data)
    }
}