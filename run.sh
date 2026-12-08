
#!/bin/bash

set -e

cd "$(dirname "$0")"

echo "======================================"
echo "       WINDOWS UAR AUTOMATION"
echo "======================================"

echo ""
echo "PHASE 1: USER DISCOVERY"
ansible-playbook -i inventory.yml 01_user_discovery.yml

echo ""
echo "PHASE 2: ROLE MAPPING"
ansible-playbook -i inventory.yml 02_role_mapping.yml

echo ""
echo "PHASE 3: ACCOUNT STATUS VALIDATION"
ansible-playbook -i inventory.yml 03_account_status_validation.yml

echo ""
echo "PHASE 4: COMPLIANCE ANALYSIS"
ansible-playbook -i inventory.yml 04_compliance_analysis.yml


# =====================================================
# Combine all VM reports into one CSV
# =====================================================

python3 - <<'PY'
import csv
import glob
import os
import sys

report_files = sorted(
    glob.glob("reports/*_uar_final_report.csv")
)

combined_file = "reports/UAR_All_VMs.csv"

if not report_files:
    print("ERROR: No final UAR reports found.")
    sys.exit(1)

with open(combined_file, "w", newline="", encoding="utf-8-sig") as output:
    writer = None

    for report_file in report_files:
        vm_name = os.path.basename(report_file).replace(
            "_uar_final_report.csv", ""
        )

        with open(report_file, "r", newline="", encoding="utf-8-sig") as source:
            reader = csv.DictReader(source)

            if not reader.fieldnames:
                continue

            if writer is None:
                fieldnames = ["VM Name"] + reader.fieldnames
                writer = csv.DictWriter(output, fieldnames=fieldnames)
                writer.writeheader()

            for row in reader:
                row_with_vm = {"VM Name": vm_name}
                row_with_vm.update(row)
                writer.writerow(row_with_vm)

print("Combined report created:", combined_file)
PY

# =====================================================
# Display combined report
# =====================================================

echo ""
echo "======================================"
echo "       COMBINED UAR REPORT"
echo "======================================"

if command -v column >/dev/null 2>&1; then
    column -s, -t reports/UAR_All_VMs.csv
else
    cat reports/UAR_All_VMs.csv
fi

echo ""
echo "======================================"
echo "       UAR COMPLETED"
echo "======================================"


echo ""
echo "======================================"
echo "       FINAL UAR REPORT"
echo "======================================"

if command -v column >/dev/null 2>&1; then
    column -s, -t reports/ca-rdp_uar_final_report.csv
else
    cat reports/ca-rdp_uar_final_report.csv
fi

echo ""
echo "======================================"
echo "       UAR COMPLETED"
echo "======================================"

echo ""
echo "======================================"
echo "          FINAL UAR REPORTS"
echo "======================================"

for report in reports/*_uar_final_report.csv; do
    [ -f "$report" ] || continue

    # Extract VM name from the report filename
    vm_name=$(basename "$report" _uar_final_report.csv)

    echo ""
    echo "======================================"
    echo "VM NAME: $vm_name"
    echo "======================================"

    if command -v column >/dev/null 2>&1; then
        column -s, -t "$report"
    else
        cat "$report"
    fi
done

echo ""
echo "======================================"
echo "          UAR COMPLETED"
echo "======================================"
