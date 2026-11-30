# OpenPonk BPMN Validation Rules

Validation rules implemented in OpenPonk BPMN, inspired by *BPMN Method and Style*, `bpmnlint`, and Signavio Best Practice.

Severity levels:

- **Guaranteed** — Enforced directly by the editor; invalid connections or containment cannot be modeled.
- **Error** — Structural or semantic BPMN violation that should be fixed because it can prevent valid process execution.
- **Warning** — Style or modeling best-practice issue; the model may still be structurally valid according to BPMN 2.0.

## Sequence Flow

### SF01

**Severity:** Guaranteed

Sequence Flow must connect to a flow node (Activity, Gateway, or Event) at both ends.

### SF02

**Severity:** Guaranteed

Sequence Flow may not cross a Pool (Process) or Sub-Process boundary.

## Message Flow

### MF01

**Severity:** Guaranteed

Message Flow may not connect nodes in the same Process (Pool).

## All Nodes

### AN01

**Severity:** Error

All flow nodes other than Start Events, Boundary Events, and catching Link Intermediate Events must have an incoming Sequence Flow. Compensation Activities and Event Sub-Processes must **not** have an incoming Sequence Flow. Nodes inside an Ad-Hoc Sub-Process are exempt.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/232329463-1311c5fa-acbd-431d-bebb-1f9e0d94acca.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/232330011-797e189f-52e6-4ddf-be57-1a86c134fa63.png" height="120px"/>

### AN02

**Severity:** Error

All flow nodes other than End Events and throwing Link Intermediate Events must have an outgoing Sequence Flow. Compensation Activities and Event Sub-Processes must **not** have an outgoing Sequence Flow. Nodes inside an Ad-Hoc Sub-Process are exempt.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/234981230-7ea45d5a-8c48-42c7-b359-daf7d2c27ed6.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/232330011-797e189f-52e6-4ddf-be57-1a86c134fa63.png" height="120px"/>

### AN03

**Severity:** Error

Only Exclusive, Inclusive, or Complex Gateways and Activities (not Events, Parallel Gateways, or Event-Based Gateways) may have an outgoing Default Sequence Flow. They may have at most one Default Sequence Flow and must also have at least one alternative outgoing Sequence Flow.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/234985855-922c0ef7-7273-427b-9f47-8e5704be25a8.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/234986356-3d365506-444d-43cb-b126-c3a4f7675cc0.png" height="200px"/>

### AN04

**Severity:** Warning

Outgoing Message Flow should be labeled with the exchanged message name.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/234990776-8c1f8154-d04c-40cf-8522-e6e197f769b5.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/234990993-cd8788db-f132-43f5-8264-c6635d880ffb.png" height="200px"/>

### AN05

**Severity:** Warning

All semantic nodes—except untyped (`None`) Start Events, Parallel Gateways, Event-Based Gateways, and non-splitting Gateways (at most one outgoing Sequence Flow)—should be labeled.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/234989596-cbdcc7e1-4f23-4133-898c-0e75dfd87970.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/234989876-1f5f343a-c940-4e78-9ef3-093b8499424c.png" height="200px"/>

### AN06

**Severity:** Error

A flow node may not have solely Conditional outgoing Sequence Flows; there must be at least one unconditional or default alternative.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235211929-e5a1ad05-0d50-4056-b46e-83631c7ecf44.png" height="120px"/>

**Correct:**  
*(Note: splitting directly from an Activity triggers a warning from [AC05](#ac05).)*

<img src="https://user-images.githubusercontent.com/61189344/235212295-598c7c5c-aa81-4ad8-8949-14d86da6869a.png" height="200px"/>

### AN07

**Severity:** Warning

A Data Object should be connected to a process element via a Data Flow, and a Text Annotation should be connected to a diagram element via an Association.

## Start Event

### SE01

**Severity:** Guaranteed

Start Event must not have an incoming Sequence Flow.

### SE02

**Severity:** Guaranteed

Start Event must not have an outgoing Message Flow.

### SE03

**Severity:** Warning

Start Event of type Message (`Receive`) should have an incoming Message Flow.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235220138-fa124ec2-d9de-403a-8d9c-c426e4d99ddc.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235218507-c0711acb-5c77-4185-9b54-d6f60f9f9f4c.png" height="120px"/>

### SE04

**Severity:** Error

Start Event with an incoming Message Flow must be of Message (`Receive`), Multiple, or Parallel Multiple type.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235218663-0ebbfbd7-0308-48ae-9bef-3c44c771a9e2.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235218507-c0711acb-5c77-4185-9b54-d6f60f9f9f4c.png" height="120px"/>

### SE05

**Severity:** Error

Start Events of type Error, Compensation, or None cannot be Non-Interrupting. Start Events of type Error, Escalation, Compensation, or Non-Interrupting may only be used inside a Sub-Process.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235218901-9eeef02d-1eb8-4b53-bf44-6e356fb17af7.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235219357-a9a56008-b239-4944-b205-57758b2931d6.png" height="200px"/>

### SE06

**Severity:** Error

A Start Event inside an embedded Sub-Process (connected to Sequence Flows) must be of `None` type. A Start Event inside an Event Sub-Process must have an explicit event trigger type.

## End Event

### EE01

**Severity:** Guaranteed

End Event must not have an outgoing Sequence Flow.

### EE02

**Severity:** Guaranteed

End Event must not have an incoming Message Flow.

### EE03

**Severity:** Warning

End Event of type Message (`Send`) should have an outgoing Message Flow.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235220423-39269ea7-fd83-411c-b98e-0b246d299954.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235220676-5ff21a18-7e67-43cd-ab6b-efd7248af701.png" height="120px"/>

### EE04

**Severity:** Error

End Event with an outgoing Message Flow must be of Message (`Send`) or Multiple Throw type.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235221012-fc9eca7b-736b-49ee-af67-feeb36072f8d.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235220676-5ff21a18-7e67-43cd-ab6b-efd7248af701.png" height="120px"/>

## Boundary Event

### BE01

**Severity:** Guaranteed

Boundary Event must not have an incoming Sequence Flow.

### BE02

**Severity:** Error

A Boundary Event must have exactly one outgoing Sequence Flow, except for a Compensation Boundary Event—which must not have any outgoing Sequence Flow and must instead have an outgoing Association to a compensation Activity or Sub-Process.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235221417-4cf382b9-2630-4c79-8564-11b335cc05d5.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235221639-5037a8f1-6474-423f-a4a6-08e0295336d8.png" height="200px"/>

### BE03

**Severity:** Warning

An Error Boundary Event attached to a Sub-Process should have a matching Error End Event inside the Sub-Process.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235223618-6b9e79b9-23e4-4114-8dd1-b481c2727780.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235223694-8bb08391-f226-494f-8148-b34b600957fb.png" height="200px"/>

### BE04

**Severity:** Warning

An Escalation Boundary Event attached to a Sub-Process should have a matching throwing Escalation Intermediate or End Event inside the Sub-Process.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235223889-166ab7f3-ec69-4b7b-b89f-97b0406b573b.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235223986-2a197441-5110-4a9a-bc2f-9618384814f5.png" height="200px"/>

### BE05

**Severity:** Error

Error, Cancel, and Compensation Boundary Events may not be Non-Interrupting.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235222673-40501c46-8f38-41e2-b8ae-bbe820d0ff6d.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235222789-188eb07c-9e00-417b-91ac-d6d011fa21a8.png" height="120px"/>

## Intermediate Event

### IE01

**Severity:** Warning

Intermediate Event of type Message Receive should have an incoming Message Flow.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235224320-96db49df-7c93-4999-9836-2fae9a2b319f.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235224497-153af81d-4267-443c-b733-5cf2daf5e366.png" height="120px"/>

### IE02

**Severity:** Warning

Intermediate Event of type Message Send should have an outgoing Message Flow.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235224886-323d858d-1436-4906-8427-439f33d69618.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235225027-8d299959-b2d2-4462-9312-7b37e63c79fc.png" height="120px"/>

### IE03

**Severity:** Error

Intermediate Event with an incoming Message Flow must be of Message (`Receive`), Multiple, or Parallel Multiple type.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235225455-7104271d-fc0e-4fcc-ae49-89835a0ae5af.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235224497-153af81d-4267-443c-b733-5cf2daf5e366.png" height="120px"/>

### IE04

**Severity:** Error

Intermediate Event with an outgoing Message Flow must be of Message (`Send`) or Multiple Throw type.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235225318-27dcf914-c328-4b41-a754-ff037035e716.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235225027-8d299959-b2d2-4462-9312-7b37e63c79fc.png" height="120px"/>

### IE05

**Severity:** Error

Intermediate Link Events must have a non-empty name for pairing within the same Process (Pool) or Sub-Process scope. Each throwing Link Event must match exactly one catching Link Event with the same name in the same scope, and each catching Link Event must have a unique name and at least one matching throwing Link Event in the same scope.

## Gateway

### GW01

**Severity:** Guaranteed

Gateway must not have an incoming or outgoing Message Flow.

### GW02

**Severity:** Error

Every Gateway must act as a splitting Gateway (more than one outgoing Sequence Flow) or a merging Gateway (more than one incoming Sequence Flow).

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235251173-002c1c54-798f-46bd-ba27-e49eb25e85ca.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235251617-acc9d74f-87f0-4e40-b3ec-29c52a6a7054.png" height="200px"/>

### GW03

**Severity:** Warning

Gateway should not be both merging and splitting simultaneously.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235251929-49e0fc52-6dbc-4db8-af5b-2a2f8c49713e.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235252167-3e55d9f0-08b0-4f46-af13-86473015cc2e.png" height="200px"/>

### GW04

**Severity:** Error

An Event-Based Gateway may only have outgoing Sequence Flows targeting catching Intermediate Events (`Message`, `Timer`, `Conditional`, `Signal`, `Multiple`, `Parallel Multiple`) or Receive Tasks. It cannot mix Receive Tasks with Message Intermediate Events, and Receive Tasks connected to it cannot have attached Boundary Events.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235252702-269ebdc5-9e6a-4597-ae21-43e1aa0abb84.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235254484-6fa4d601-cf3e-4af3-8111-1a7f501fbd70.png" height="200px"/>

### GW05

**Severity:** Error

Sequence Flows leading from a Parallel or Event-Based Gateway must not be Conditional or Default flows.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235254788-ea490825-d42e-49ba-9ce6-dfdf82058aa7.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235254484-6fa4d601-cf3e-4af3-8111-1a7f501fbd70.png" height="200px"/>

### GW06

**Severity:** Error

Sequence Flows leading from a non-Parallel, non-Event-Based Gateway must not be of Conditional type (diamond marker at the beginning of the flow).

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235255003-c3c07faa-89a5-47ba-ada4-336a75f5ecf0.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235255133-18993565-9ebd-44dc-84f8-777e1382ae5a.png" height="200px"/>

### GW07

**Severity:** Warning

Non-default Sequence Flows leading from a diverging Exclusive, Inclusive, or Complex Gateway should be labeled to answer the Gateway condition.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235255305-281ad76c-397c-48aa-be0c-bab2de07f290.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235255133-18993565-9ebd-44dc-84f8-777e1382ae5a.png" height="200px"/>

## Activity

### AC01

**Severity:** Warning

Activity of type Message Receive should have an incoming Message Flow.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235226708-a242a02e-74c3-47aa-99a3-e8a5c09084c6.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235226812-9dfff399-d541-4c00-a5e6-9034bfdcfd22.png" height="120px"/>

### AC02

**Severity:** Warning

Activity of type Message Send should have an outgoing Message Flow.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235227251-c3891446-dc42-414f-960c-2663e512fdfc.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235227451-b35b0c77-22d8-46eb-8354-5c7049892e10.png" height="120px"/>

### AC03

**Severity:** Error

Activity of type Message Send cannot have an incoming Message Flow.

### AC04

**Severity:** Error

Activity of type Message Receive cannot have an outgoing Message Flow.

### AC05

**Severity:** Warning

Activity should not be used to merge or split Sequence Flows; use an explicit Gateway instead.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235212295-598c7c5c-aa81-4ad8-8949-14d86da6869a.png" height="200px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235228863-aa463f88-8db8-4b86-8972-a8d8a43f546d.png" height="200px"/>

## Process (Pool)

### PR01

**Severity:** Guaranteed

Pool cannot contain another Pool.

### PR02

**Severity:** Error

Every Process (root model without Pools, white-box Pool, empty non-collaboration Pool, or non-ad-hoc expanded Sub-Process) must contain at least one Activity or Sub-Process.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235256937-9d71dc19-bde1-4b45-9e61-92c24637e519.png" height="120px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/232330011-797e189f-52e6-4ddf-be57-1a86c134fa63.png" height="120px"/>

### PR04

**Severity:** Warning

If a diagram contains a Pool, all flow nodes and Data Objects should be drawn inside Pools rather than directly on the root canvas.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235257806-106bde50-94c9-4f9a-926a-8fcdb94b3e21.png" height="250px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235257973-687f5200-812b-4d12-a7f0-9814eb3bb78b.png" height="250px"/>

### PR05

**Severity:** Error

A Pool can be the target of an incoming Message Flow only as a Black-Box Pool (containing no internal elements). Otherwise, connect the Message Flow to an internal Activity or Event.

**Incorrect:**  
<img src="https://user-images.githubusercontent.com/61189344/235258664-53bf8d44-467b-47d7-adc0-0041fc3b0915.png" height="250px"/>

**Correct:**  
<img src="https://user-images.githubusercontent.com/61189344/235258936-d46977c5-a9f6-4bf5-b038-14140f5b28ef.png" height="250px"/>

### PR06

**Severity:** Error

A Pool can be the source of an outgoing Message Flow only as a Black-Box Pool (containing no internal elements). Otherwise, connect the Message Flow from an internal Activity or Event.

*(Outgoing counterpart of [PR05](#pr05).)*

### PR07

**Severity:** Warning

Every Process (root model without Pools, white-box Pool, empty non-collaboration Pool, or non-ad-hoc expanded Sub-Process) should contain at least one Start Event and at least one End Event.
