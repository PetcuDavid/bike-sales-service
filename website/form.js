const form = document.querySelector("form");
const segment = document.querySelector("#segment");
const companyField = document.querySelector("#company-field");
const company = document.querySelector("#company");
const submit = form.querySelector("button");
const config = window.webToLeadConfig;

function updateCompany() {
  const isFleet = segment.value === "Fleet";
  companyField.hidden = !isFleet;
  company.disabled = !isFleet;
  company.required = isFleet;
  if (!isFleet) {
    company.value = "";
  }
}

segment.addEventListener("change", updateCompany);
updateCompany();

if (config &&
    /^00D[a-zA-Z0-9]{12}(?:[a-zA-Z0-9]{3})?$/.test(config.orgId) &&
    /^00N[a-zA-Z0-9]{12}(?:[a-zA-Z0-9]{3})?$/.test(config.segmentField)) {
  const endpoint = new URL("https://webto.salesforce.com/servlet/servlet.WebToLead");
  endpoint.searchParams.set("encoding", "UTF-8");
  endpoint.searchParams.set("orgId", config.orgId);
  form.action = endpoint.href;
  segment.name = config.segmentField;
  document.querySelector("#org-id").value = config.orgId;
  document.querySelector("#return-url").value = new URL("confirmare.html", location.href).href;
  submit.disabled = false;

  form.addEventListener("submit", (event) => {
    updateCompany();
    for (const control of form.querySelectorAll("input:not([type=hidden]), textarea")) {
      control.value = control.value.trim();
    }
    if (!form.reportValidity()) {
      event.preventDefault();
      return;
    }
    submit.disabled = true;
  });

  window.addEventListener("pageshow", () => {
    updateCompany();
    submit.disabled = false;
  });
} else {
  document.querySelector("#form-error").hidden = false;
}
