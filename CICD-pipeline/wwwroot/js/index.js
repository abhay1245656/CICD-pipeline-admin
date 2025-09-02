function myFunction() {
    fetch("/GitHub/GetWorkflows")
        .then((res) => res.json())
        .then((data) => {
                const tbody = document.getElementById("workflowBody");
                tbody.innerHTML = "";
                data = data.filter((x) => x.state == "active");
                data.forEach((wf) => {
                            const row = `
                        <tr>
                            <td>${wf.id}</td>
                            <td>${wf.name}</td>
                            <td>${wf.path}</td>
                            <td>${wf.state}</td>
                           <td>
                            ${wf.isActive == false
                        ? `<button onclick="openModal('${wf.id}','${wf.name}','${wf.isActive}')"  style="opacity:0.5">Runs Workflow</button>`
                        : `<button onclick="openModal('${wf.id}','${wf.name}','${wf.isActive}','${wf.path}')">Run Workflow</button>`
                    }
                        </td>
                        </tr>`;
                tbody.innerHTML += row;
            });
        });
}

window.onload = function () {
    myFunction();
};

let selectedWorkflowId = null;
let selectedWorkflowName = "";
let inputs = null;
function openModal(wfId, wfName, isActive, path) {
    fetch("/GitHub/GetWorkflowInputs", {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
        },
        body: JSON.stringify({ path: path }),
    })
        .then((res) => res.json())
        .then((res) => {
            inputs = res.inputs;
            const model = document.getElementById("DynamicModel");
            model.style.display = "block";
            const innerModel = document.getElementById("modelContent");
            innerModel.innerHTML = res.htmlContent;
        });
    if (isActive == "false") {
        return;
    }
    selectedWorkflowId = wfId;
    selectedWorkflowName = wfName;
}

function submitForm(event) {
    event.preventDefault();
    const loader = document.getElementById("loader");
    loader.style.display = "inline-block";
    document.getElementById("loaderOverlay").style.display = "flex";
    if (!selectedWorkflowId) {
        alert("No workflow selected.");
        return;
    }

    let payload = {};
    inputs.forEach((x) => {
        const el = document.getElementById(x);
        if (!el) return;

        if (el.type === "checkbox") {
            payload[x] = el.checked;
        } else if (el.tagName === "SELECT") {
            payload[x] = el.value;
        } else {
            payload[x] = el.value;
        }
    });

    let bodyPayload = {
        id: selectedWorkflowId,
        payload: JSON.stringify(payload),
        branch: "main",
        workFlowName: selectedWorkflowName,
    };

    fetch("/GitHub/RunWorkflow", {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
        },
        body: JSON.stringify(bodyPayload),
    })
        .then((res) => res.json())
        .then((data) => {
            if (!data?.success) {
                document.getElementById(
                    "statusLogs"
                ).innerHTML = `<p>No logs found!</p>`;
            }
            let statusClass = "status-default";
            let icon = "⏳";

            if (data.status === "completed") {
                if (data.conclusion === "success") {
                    statusClass = "status-success";
                    icon = "✅";
                } else {
                    statusClass = "status-failure";
                    icon = "❌";
                }
            } else if (data.status === "in_progress") {
                statusClass = "status-progress";
                icon = "⏳";
            } else if (data.status === "queued") {
                statusClass = "status-queued";
                icon = "📋";
            } else if (!data.success) {
                statusClass = "status-failure";
                icon = "❌";
                document.getElementById(
                    "statusLogs"
                ).innerHTML = `<p>No logs found!</p>`;
            }

            let html = `<div class="status-box ${statusClass}">
                            <span class="status-icon">${icon}</span>
                            <span class="status-text">Status: ${data.status}</span>`;
            if (data.conclusion) {
                html += `<br><span class="conclusion-text">Conclusion: ${data.conclusion}</span>`;
            }
            if (data.createdAt) {
                html += `<br><span class="created-text">Started At: ${data.createdAt}</span>`;
            }
            if (data.url) {
                html += `<br><a href="${data.url}" target="_blank" class="view-link">🔗 View on GitHub</a>`;
            }
            html += `</div>`;
            const loader = document.getElementById("loader");
            loader.style.display = "none";
            document.getElementById("statusDiv").innerHTML = html;
            document.getElementById("statusDiv").innerHTML = html;
            document.getElementById("loaderOverlay").style.display = "none";

            if (data.workplan != null && data.workplan.length > 0) {
                let logsDiv = ``;

                data.workplan.forEach((x, index) => {
                    // Step 1: Group by clean key
                    const groupedProps = {};
                    Object.entries(x.properties || {}).forEach(([key, value]) => {
                        const prefix = key.trim().charAt(0);
                        const cleanKey = key.replace(/^[~+\-]\s*/, "");

                        if (!groupedProps[cleanKey]) {
                            groupedProps[cleanKey] = {};
                        }

                        if (
                            prefix === "~" &&
                            typeof value === "string" &&
                            value.includes("→")
                        ) {
                            const [prev, curr] = value
                                .split("→")
                                .map((s) => s.trim().replace(/^'+|'+$/g, ""));
                            groupedProps[cleanKey].prev = prev;
                            groupedProps[cleanKey].curr = curr;
                        } else if (prefix === "+") {
                            groupedProps[cleanKey].curr = value;
                        } else if (prefix === "-") {
                            groupedProps[cleanKey].prev = value;
                        } else {
                            groupedProps[cleanKey].curr = value;
                        }
                    });

                    // Step 2: Decide if modified
                    const hasModified = Object.values(groupedProps).some(
                        (p) => p.prev !== undefined || p.curr !== undefined
                    );

                    // Step 3: Table header (always 3 columns now)
                    const tableHeader = `
                        <thead>
                        <tr>
                            <th style="text-align: left; padding: 6px; background: #eee; border: 1px solid #ccc; color: #1275df">Property</th>
                            <th style="text-align: left; padding: 6px; background: #eee; border: 1px solid #ccc; color: #1275df">Previous Value</th>
                            <th style="text-align: left; padding: 6px; background: #eee; border: 1px solid #ccc; color: #1275df">Current Value</th>
                        </tr>
                        </thead>`;

                    // Step 4: Generate table rows
                    const props = Object.entries(groupedProps)
                        .map(([key, { prev, curr }]) => {
                            if (prev !== undefined && curr !== undefined) {
                                return `
                    <tr>
                    <td style="padding: 4px 8px; border: 1px solid #ccc;"><strong>${key}</strong></td>
                    <td style="padding: 4px 8px; border: 1px solid #ccc; color: red;">${prev}</td>
                    <td style="padding: 4px 8px; border: 1px solid #ccc; color: green;">${curr}</td>
                    </tr>`;
                            } else if (prev !== undefined) {
                                return `
                    <tr>
                    <td style="padding: 4px 8px; border: 1px solid #ccc;"><strong>${key}</strong></td>
                    <td style="padding: 4px 8px; border: 1px solid #ccc; color: red;">${prev}</td>
                    <td style="padding: 4px 8px; border: 1px solid #ccc; color: gray;">—</td>
                    </tr>`;
                            } else if (curr !== undefined) {
                                return `
                        <tr>
                        <td style="padding: 4px 8px; border: 1px solid #ccc;"><strong>${key}</strong></td>
                        <td style="padding: 4px 8px; border: 1px solid #ccc; color: gray;">—</td>
                        <td style="padding: 4px 8px; border: 1px solid #ccc; color: green;">${curr}</td>
                        </tr>`;
                            }
                            return "";
                        })
                        .join("");

                    // Step 5: Raw log toggle
                    const rawId = `rawLog${index}`;
                    const toggleFn = `toggleRaw('${rawId}', this)`;

                    logsDiv += `
                        <div style="border:1px solid #ccc; padding: 15px; margin: 15px 0; border-radius: 5px; background-color: #f9f9f9;">
                            <h4 style="margin: 0 0 10px; color: #666;">Resource Type: ${x.resourceType}</h4>
                            <h6 style="margin: 0 0 5px;">Id: ${x.id}</h6>
                            <h6 style="margin: 0 0 5px;">Name: ${x.name}</h6>
                    

                            <table style="border-collapse: collapse; width: 100%; margin-bottom: 10px;">
                                ${tableHeader}
                                <tbody>
                                ${props}
                                </tbody>
                            </table>

                            <button onclick="${toggleFn}" style="margin-bottom: 5px;">Show Raw Log</button>
                            <pre id="${rawId}" style="display: none; max-height: 200px; overflow: auto; background: #1e1e1e; color: #dcdcdc; padding: 10px; font-size: 13px; border-radius: 4px;">
                            ${x.rawBlock.join("\n")}
                            </pre>
                        </div>`;
                });

                document.getElementById("statusLogs").innerHTML = logsDiv;
            }

            loader.style.display = "none";
            CloseModal();
        })
        .catch((error) => {
            CloseModal();
            const loader = document.getElementById("loader");
            loader.style.display = "none";
            document.getElementById("statusLogs").innerHTML = `<p>No logs found!</p>`;
            document.getElementById("loaderOverlay").style.display = "none";
            document.getElementById(
                "statusDiv"
            ).innerHTML = `<div class="status-box status-failure">❌ Error: ${error}</div>`;
        });
}
function toggleRaw(id, btn) {
    const pre = document.getElementById(id);
    if (pre.style.display === "none") {
        pre.style.display = "block";
        btn.textContent = "Hide Raw Log";
    } else {
        pre.style.display = "none";
        btn.textContent = "Show Raw Log";
    }
}

function CloseModal() {
    document.getElementById("DynamicModel").style.display = "none";
}

window.onclick = function (event) {
    const modal = document.getElementById("DynamicModel");
    if (event.target === modal) {
        modal.style.display = "none";
    }
};