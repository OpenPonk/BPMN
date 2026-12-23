# BPMN

**BPMN** (Business Process Model and Notation) lets you model business processes, organizational pools and lanes, events, gateways, sub-processes, data objects, and message exchanges, then validate, simulate, and export your model as BPMN XML.

![BPMN Order Fulfillment example diagram](../images/notation-bpmn.png)

## Palette and Key Elements

| Group | Palette Tools | Key Properties |
| --- | --- | --- |
| **Activities & Sub-Processes** | **Activity**, **Expanded SubProcess**, **Collapsed SubProcess** | **Type** (`None`, `Service`, `User`, `Manual`, `Send`, `Receive`), **Is Call Activity?**, **Marker** (`None`, `MarkerParallel`, `MarkerSequential`, `MarkerLoop`, `MarkerCompensation`, `MarkerAdhoc`). |
| **Events** | **Start Event**, **Intermediate Event**, **End Event**, **Boundary Event** | Event **Type** (`None`, `Timer`, `Receive`/`Send`, `Conditional`, `Escalation`, `Error`, `Cancel`, `Compensation`, `Signal`, `Link`, `Multiple`, `ParallelMultiple`, `Terminate`) and **Is Non-Interrupting** (Start/Boundary). |
| **Gateways** | **Gateway** | **Type** (`Exclusive (empty)`, `Exclusive`, `Inclusive`, `Parallel`, `Complex`, `Eventbased`). |
| **Swimlanes** | **Pool**, **Lane** | Organize responsibilities across participants (**Pool**) and roles/departments (**Lane** inside a Pool). |
| **Flows & Artifacts** | **Sequence Flow**, **Message Flow**, **Data Flow**, **Association**, **Data Object**, **Annotation** | Sequence Flow **Type** (`Normal`, `Default`, `Conditional`), Data Object **Type** (`DataObject`, `DataInput`, `DataOutput`, `DataStore`), **Association direction**, **Text**. |

Place **Boundary Event** directly on the border of an **Activity** or **SubProcess**, and place **Lane** inside a **Pool**.

## Notation-Specific Tools and Workflows

- **Process Flow layout:** Click **Diagram → Layout → Process Flow** to arrange pools, lanes, and flows from left to right. General layouts are also available under **Diagram → Layout** (see [Working with Diagrams](../working-with-diagrams.md)).
- **Model validation:**
  - Click **Model → Validations → Validate model** to run **36** BPMN validation rules. Results appear in the validation panel and highlight offending elements on the diagram.
  - The validation panel enables **Auto-refresh** by default to update results automatically as you edit, undo, or redo (pausing automatically with a status banner and manual **Re-run** if validation becomes slow on very large models), and appends `(off-diagram)` to issues on elements currently hidden from the diagram.
  - Click **Model → Validations → Remove highlights** to clear validation highlights.
- **Process simulation:**
  - Click **Model → Simulation** to open the simulation window.
  - Use **Play** / **Pause**, **Step**, **Reset**, **Configure**, **Step delay**, and **Animate steps** to watch tokens move through your process.
  - Editing the model reloads the simulation automatically before stepping; editing after stepping pauses playback and shows a **Reload** banner until you click **Reload** or **Reset**.
- **BPMN XML export:**
  - Click **Model → Export as XML...** to save the BPMN model to an XML file.

## BPMN Settings

- **BPMN Validations:** Enable or disable individual BPMN validation rules.
  - [Open BPMN Validations Settings](openponk://action/settings/bpmnValidations) (menu: **OpenPonk → Settings → BPMN Validations**).

## Built-In Examples

Open an example directly inside OpenPonk, or select **BPMN** under **Quick Start** in **OpenPonk Project Browser**:

- [Open Order Fulfillment](openponk://template/OPBPMNPlugin/Order%20Fulfillment) — Multi-pool order process with lanes, sub-process, timer boundary event, data object, and message flow.
- [Open All Elements and Types](openponk://template/OPBPMNPlugin/All%20Elements%20and%20Types) — Visual reference showing every supported BPMN element and event/gateway/activity marker type.
