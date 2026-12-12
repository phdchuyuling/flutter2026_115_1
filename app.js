/*
 * BMI 計算器互動程式
 * 公式與成人體位門檻依衛生福利部國民健康署公開資料實作。
 * BMI = 體重（公斤）÷ 身高（公尺）²；分類門檻：18.5、24、27。
 */
const BMI_MIN = 10;
const BMI_MAX = 40;
const HEALTHY_BMI_MIN = 18.5;
const HEALTHY_BMI_MAX = 24;

const form = document.querySelector("#bmi-form");
const heightInput = document.querySelector("#height");
const weightInput = document.querySelector("#weight");
const formMessage = document.querySelector("#form-message");
const resultPanel = document.querySelector("#result-panel");
const bmiValue = document.querySelector("#bmi-value");
const needle = document.querySelector("#needle");
const classification = document.querySelector("#classification");
const classificationText = document.querySelector("#classification-text");
const healthMessage = document.querySelector("#health-message");
const healthyRangeValue = document.querySelector("#healthy-range-value");
const resultCaption = document.querySelector("#result-caption");
let bmiAnimationFrame = 0;

// 將 BMI 數值區間換算成半圓弧角度，讓圖例與官方分級使用相同門檻。
function describeArc(startValue, endValue) {
  const centerX = 150;
  const centerY = 150;
  const radius = 116;
  const startAngle = Math.PI - ((startValue - BMI_MIN) / (BMI_MAX - BMI_MIN)) * Math.PI;
  const endAngle = Math.PI - ((endValue - BMI_MIN) / (BMI_MAX - BMI_MIN)) * Math.PI;
  const startX = centerX + radius * Math.cos(startAngle);
  const startY = centerY - radius * Math.sin(startAngle);
  const endX = centerX + radius * Math.cos(endAngle);
  const endY = centerY - radius * Math.sin(endAngle);
  return `M ${startX.toFixed(2)} ${startY.toFixed(2)} A ${radius} ${radius} 0 0 1 ${endX.toFixed(2)} ${endY.toFixed(2)}`;
}

// 頁面載入時繪製四段彩色儀表弧；肥胖區間依官方標準自 BMI 27 起。
const gaugeBands = [
  { name: "underweight", start: BMI_MIN, end: HEALTHY_BMI_MIN },
  { name: "healthy", start: HEALTHY_BMI_MIN, end: HEALTHY_BMI_MAX },
  { name: "overweight", start: HEALTHY_BMI_MAX, end: 27 },
  { name: "obesity", start: 27, end: BMI_MAX },
];

gaugeBands.forEach((band) => {
  const segment = document.querySelector(`[data-segment="${band.name}"]`);
  segment.setAttribute("d", describeArc(band.start, band.end));
});

// 依序判斷官方成人 BMI 分級，採用明確的上下界避免臨界值重疊。
function classifyBMI(bmi) {
  if (bmi < HEALTHY_BMI_MIN) {
    return {
      key: "underweight",
      label: "體重過輕",
      message: "可從均衡飲食與規律活動著手，逐步維持健康體能。",
    };
  }
  if (bmi < HEALTHY_BMI_MAX) {
    return {
      key: "healthy",
      label: "健康體重",
      message: "目前落在健康體位範圍，持續均衡飲食與活動就很好。",
    };
  }
  if (bmi < 27) {
    return {
      key: "overweight",
      label: "體重過重",
      message: "可留意飲食與日常活動，循序建立健康體重管理習慣。",
    };
  }
  return {
    key: "obesity",
    label: "肥胖",
    message: "建議從生活型態開始調整，必要時可諮詢醫療專業人員。",
  };
}

// 將數字以動畫方式更新；實際顯示值仍四捨五入至小數點後一位。
function animateBMI(targetBMI) {
  if (bmiAnimationFrame) cancelAnimationFrame(bmiAnimationFrame);
  const displayedValue = Number.parseFloat(bmiValue.textContent);
  const startValue = Number.isFinite(displayedValue) ? displayedValue : 0;
  const startTime = performance.now();
  const duration = 620;

  function updateNumber(now) {
    const progress = Math.min((now - startTime) / duration, 1);
    const easedProgress = 1 - (1 - progress) ** 3;
    const currentValue = startValue + (targetBMI - startValue) * easedProgress;
    bmiValue.textContent = currentValue.toFixed(1);
    if (progress < 1) {
      bmiAnimationFrame = requestAnimationFrame(updateNumber);
    } else {
      bmiAnimationFrame = 0;
    }
  }

  bmiAnimationFrame = requestAnimationFrame(updateNumber);
}

function showError(message, inputToFocus) {
  formMessage.textContent = message;
  if (inputToFocus) inputToFocus.focus();
}

// 使用表單 submit 事件，讓按下按鈕或在欄位按 Enter 都會計算。
form.addEventListener("submit", (event) => {
  event.preventDefault();
  formMessage.textContent = "";

  const heightText = heightInput.value.trim();
  const weightText = weightInput.value.trim();

  if (!heightText || !weightText) {
    const firstMissingInput = !heightText ? heightInput : weightInput;
    showError("請填寫身高與體重後再計算。", firstMissingInput);
    return;
  }

  const heightCm = Number(heightText);
  const weightKg = Number(weightText);
  if (!Number.isFinite(heightCm) || heightCm <= 0) {
    showError("身高請輸入大於 0 的有效數值（公分）。", heightInput);
    return;
  }
  if (!Number.isFinite(weightKg) || weightKg <= 0) {
    showError("體重請輸入大於 0 的有效數值（公斤）。", weightInput);
    return;
  }

  const heightM = heightCm / 100;
  const bmi = weightKg / (heightM * heightM);
  const category = classifyBMI(bmi);
  const healthyMinimum = HEALTHY_BMI_MIN * heightM * heightM;
  const healthyMaximum = HEALTHY_BMI_MAX * heightM * heightM;
  const gaugeBMI = Math.min(Math.max(bmi, BMI_MIN), BMI_MAX);
  const needleAngle = -90 + ((gaugeBMI - BMI_MIN) / (BMI_MAX - BMI_MIN)) * 180;

  animateBMI(bmi);
  needle.style.transform = `rotate(${needleAngle}deg)`;
  classification.dataset.state = category.key;
  classificationText.textContent = category.label;
  healthMessage.textContent = category.message;
  healthyRangeValue.innerHTML = `${healthyMinimum.toFixed(1)}–&lt;${healthyMaximum.toFixed(1)} <small>kg</small>`;
  resultCaption.textContent = "依國民健康署成人 BMI 標準判讀";
  resultPanel.classList.remove("result-ready");
  requestAnimationFrame(() => resultPanel.classList.add("result-ready"));
});

// 重新設定後清空結果與錯誤，並將指針回到量表起點。
form.addEventListener("reset", () => {
  requestAnimationFrame(() => {
    formMessage.textContent = "";
    if (bmiAnimationFrame) cancelAnimationFrame(bmiAnimationFrame);
    bmiAnimationFrame = 0;
    bmiValue.textContent = "--.-";
    needle.style.transform = "rotate(-90deg)";
    classification.dataset.state = "empty";
    classificationText.textContent = "等待計算";
    healthMessage.textContent = "填入身高與體重，查看成人 BMI 參考結果。";
    healthyRangeValue.innerHTML = "-- <small>kg</small>";
    resultCaption.textContent = "完成資料輸入後查看分析";
    resultPanel.classList.remove("result-ready");
  });
});
