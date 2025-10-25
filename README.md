# FarmLink

**Transparent Agricultural Supply Chain on Blockchain**

## Mission

FarmLink bridges the gap between farmers and consumers by creating a transparent, traceable food supply chain. Every product's journey from farm to table is recorded immutably on the blockchain, ensuring food safety, fair pricing, and farmer accountability.

## The Problem We Solve

Modern agriculture suffers from:
- **Lack of transparency**: Consumers don't know where their food comes from
- **Price manipulation**: Middlemen reduce farmer profits
- **Food safety concerns**: No reliable way to trace contaminated products
- **Certification fraud**: Fake organic and quality certifications
- **Inefficient recalls**: Impossible to quickly identify affected batches

FarmLink addresses all these issues through blockchain technology.

## Platform Benefits

### For Farmers
- **Direct Market Access**: Connect with buyers without intermediaries
- **Fair Pricing**: Set your own prices and keep more profits
- **Reputation Building**: Build trust through transparent quality records
- **Certification Proof**: Showcase organic and quality certifications immutably
- **Harvest Tracking**: Document every crop batch with complete metadata

### For Buyers & Retailers
- **Source Verification**: Know exactly where products originate
- **Quality Assurance**: Access inspection records before purchasing
- **Rapid Recalls**: Identify affected batches instantly during safety issues
- **Compliance Documentation**: Meet regulatory traceability requirements
- **Consumer Trust**: Provide verifiable farm-to-table information

### For Quality Inspectors
- **Professional Registry**: Build credibility as a certified inspector
- **Specialization Recognition**: Highlight expertise in specific crops
- **Performance Tracking**: Maintain inspection history and ratings
- **Fair Compensation**: Set and collect inspection fees directly

### For Consumers
- **Complete Transparency**: Scan QR codes to see full product history
- **Safety Confidence**: Verify inspections and certifications
- **Informed Choices**: Choose products based on farming practices
- **Support Local**: Identify and support local farmers

## Smart Contract Architecture

### Farmer Enrollment
```clarity
(enroll-farmer)
```
Registers farmer with the platform, enabling produce batch registration.

### Produce Batch Registration
```clarity
(register-produce-batch crop-variety unit-price quantity harvest-date expiry-date notes origin organic)
```

Comprehensive batch tracking including:
- **crop-variety**: Product type (tomatoes, corn, wheat, etc.)
- **unit-price**: Price per unit (minimum 75 units)
- **quantity**: Batch size in kilograms (max 1,000,000 kg)
- **harvest-date**: When crop was harvested
- **expiry-date**: Product expiration
- **notes**: Growing conditions, variety details, etc.
- **origin**: Farm name and location
- **organic**: Organic certification status

### Inspector Registration
```clarity
(enroll-inspector specialization)
```
Certify as a quality inspector with area of expertise.

### Data Queries
```clarity
(fetch-farmer principal)
(fetch-batch batch-id)
(fetch-shipment shipment-id)
(get-treasury)
```

## Data Structures

### Farmer Profile
- Certification status
- Total batches produced
- Quality score (0-1000)
- Operating status
- Enrollment timestamp
- Last harvest date
- Cumulative earnings

### Produce Batch
- Farmer blockchain address
- Crop type and variety
- Pricing information
- Quantity in kilograms
- Market availability
- Inspection count
- Harvest timestamp and date
- Expiration date
- Production notes
- Farm origin details
- Organic certification

### Shipment Log
- Buyer information
- Transaction value
- Delivery status
- Shipping timestamp
- Tracking details
- Carrier information
- Weight
- Destination

## Economic Framework

- **Traceability Fee**: 75 units minimum per batch
- **Platform Fee**: 1.5% on transactions
- **Treasury System**: Funds platform maintenance and development
- **Capacity Limits**: 600 batches per farmer prevents system abuse

## Getting Started

### System Requirements
- Stacks blockchain wallet
- STX tokens for gas fees
- Internet connection

### Installation

1. **Clone Repository**
```bash
git clone https://github.com/onyeogalu/farmlink
cd farmlink
```

2. **Install Dependencies**
```bash
npm install
```

3. **Setup Clarinet**
```bash
clarinet integrate
```

4. **Deploy Contract**
```bash
clarinet deploy --network testnet
```

## Usage Examples

### Register as Farmer
```clarity
(contract-call? .farmlink enroll-farmer)
```

### Register Tomato Harvest
```clarity
(contract-call? .farmlink register-produce-batch
    "Organic Roma Tomatoes"
    u1500
    u5000
    u1698796800
    u1701388800
    "Grown using drip irrigation, no pesticides, heirloom variety"
    "Sunshine Valley Farm, County Road 42, Iowa"
    true)
```

### Query Batch Information
```clarity
(contract-call? .farmlink fetch-batch u1)
```

## Integration Possibilities

### QR Code Generation
Generate unique QR codes for each batch that consumers can scan to view:
- Farm origin
- Harvest date
- Inspection records
- Journey to retail

### ERP System Integration
Connect existing farm management software:
- Automatic batch registration at harvest
- Inventory synchronization
- Sales tracking
- Financial reporting

### Retail POS Integration
Enable retailers to:
- Verify batch authenticity at receiving
- Display traceability info to customers
- Manage recalls efficiently

## Quality Assurance

### Inspection Process
1. Inspector registers on platform
2. Farmer requests inspection
3. Inspector performs on-site quality check
4. Inspection results recorded on-chain
5. Batch receives quality certification

### Rating System
Both farmers and inspectors build reputations through:
- Successful transactions
- Quality consistency
- Timely deliveries
- Accurate reporting

## Food Safety & Recalls

### Rapid Response
When contamination is detected:
1. Identify affected batch ID
2. Query all downstream shipments
3. Notify all affected retailers instantly
4. Remove products from shelves
5. Document entire recall process on-chain

### Regulatory Compliance
Platform supports compliance with:
- FDA Food Safety Modernization Act (FSMA)
- EU General Food Law
- Local traceability regulations

## Development Roadmap

**Current Phase**
- [x] Core batch registration
- [x] Farmer and inspector enrollment
- [x] Basic traceability

**Next Phase** (Q1 2026)
- [ ] Mobile app for farmers
- [ ] Consumer-facing web app
- [ ] QR code generation system
- [ ] Payment integration

**Future Phase** (Q2-Q3 2026)
- [ ] IoT sensor integration (temperature, humidity)
- [ ] AI quality prediction
- [ ] Carbon footprint tracking
- [ ] International shipping support
- [ ] Multi-language support

## Contributing

We welcome contributions from agricultural technology enthusiasts, developers, and farming professionals. See CONTRIBUTING.md for details.
