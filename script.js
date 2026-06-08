// =========================
// CONFIGURACIÓN GLOBAL
// =========================

Chart.defaults.font.family = "Poppins";

const gradientColors = [
    "#7c3aed",
    "#9333ea",
    "#c026d3",
    "#ec4899",
    "#f97316",
    "#fb7185",
    "#a855f7",
    "#6366f1"
];

const chartOptions = {
    responsive: true,
    maintainAspectRatio: true,
    plugins: {
        legend: {
            display: false
        }
    }
};

const donutOptions = {
    responsive: true,
    maintainAspectRatio: true,
    plugins: {
        legend: {
            display: true,
            position: "bottom"
        }
    }
};

// =========================
// MARKETPLACE
// =========================

new Chart(document.getElementById("marketSalesChart"), {
    type: "bar",
    data: {
        labels: ["Salud","Smartwatch","Muebles","Notebooks","Deportes","Hogar","Alimentos","Ropa","Auriculares","Zapatillas"],
        datasets: [{
            data: [27131,26488,26178,26139,25858,25729,25408,25269,25091,25018],
            backgroundColor: gradientColors
        }]
    },
    options: chartOptions
});

new Chart(document.getElementById("marketPriceChart"), {
    type: "bar",
    data: {
        labels: ["Notebooks","Celulares","Tablets","Smartwatch","Electrodomésticos","Muebles","Auriculares","Herramientas"],
        datasets: [{
            label: "Precio promedio",
            data: [2157000,1354000,1082000,451000,374000,288000,272000,197000],
            backgroundColor: "#9333ea"
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: true,
        plugins: {
            legend: { display: false }
        }
    }
});

new Chart(document.getElementById("marketProvinceChart"), {
    type: "pie",
    data: {
        labels: ["Buenos Aires","Tucumán","Mendoza","Santa Fe","Salta","Neuquén","Córdoba","Rosario"],
        datasets: [{
            data: [622,216,205,204,197,180,175,160],
            backgroundColor: gradientColors
        }]
    },
    options: donutOptions
});

new Chart(document.getElementById("marketShippingChart"), {
    type: "doughnut",
    data: {
        labels: ["Salud","Ropa","Alimentos","Hogar","Deportes","Zapatillas","Celulares","Notebooks","Tablets","Smartwatch"],
        datasets: [{
            data: [71,68,65,64,62,61,67,59,60,63],
            backgroundColor: gradientColors
        }]
    },
    options: donutOptions
});

// =========================
// CELULARES
// =========================

new Chart(document.getElementById("cellBrandChart"), {
    type: "bar",
    data: {
        labels: ["Samsung","Realme","Oppo","Motorola","TCL","Apple","Xiaomi","Huawei"],
        datasets: [{
            data: [16429,15831,15754,15197,12224,12172,12155,9578],
            backgroundColor: gradientColors
        }]
    },
    options: chartOptions
});

new Chart(document.getElementById("cellPriceChart"), {
    type: "bar",
    data: {
        labels: ["Apple","Samsung","Huawei","Motorola","Oppo","Xiaomi","Realme","TCL"],
        datasets: [{
            data: [1800000,700000,500000,400000,390000,350000,320000,250000],
            backgroundColor: "#ec4899"
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: true,
        plugins: {
            legend: { display: false }
        }
    }
});

new Chart(document.getElementById("cellProvinceChart"), {
    type: "pie",
    data: {
        labels: ["Buenos Aires","Salta","Tucumán","Mendoza","Córdoba","Neuquén","Rosario","Santa Fe"],
        datasets: [{
            data: [29773,12983,12470,12417,11594,10487,9900,9716],
            backgroundColor: gradientColors
        }]
    },
    options: donutOptions
});

new Chart(document.getElementById("cellShippingChart"), {
    type: "doughnut",
    data: {
        labels: ["Con envío","Sin envío"],
        datasets: [{
            data: [67.2,32.8],
            backgroundColor: ["#7c3aed","#f97316"]
        }]
    },
    options: donutOptions
});

// =========================
// NOTEBOOKS
// =========================

new Chart(document.getElementById("noteBrandChart"), {
    type: "bar",
    data: {
        labels: ["Acer","Asus","Dell","MSI","HP","Lenovo","Samsung","Apple"],
        datasets: [{
            data: [9977,8313,8281,7613,7472,7135,7027,5972],
            backgroundColor: gradientColors
        }]
    },
    options: chartOptions
});

new Chart(document.getElementById("notePriceChart"), {
    type: "bar",
    data: {
        labels: ["Apple","MSI","Samsung","Dell","Asus","Lenovo","HP","Acer"],
        datasets: [{
            data: [3000000,1800000,1650000,1200000,1100000,900000,800000,700000],
            backgroundColor: "#7c3aed"
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: true,
        plugins: {
            legend: { display: false }
        }
    }
});

new Chart(document.getElementById("noteProvinceChart"), {
    type: "pie",
    data: {
        labels: ["Buenos Aires","Santa Fe","Salta","Neuquén","Córdoba","Rosario","Tucumán","Mendoza"],
        datasets: [{
            data: [19450,7200,6800,6500,6300,5900,5700,5400],
            backgroundColor: gradientColors
        }]
    },
    options: donutOptions
});

new Chart(document.getElementById("noteShippingChart"), {
    type: "doughnut",
    data: {
        labels: ["Con envío","Sin envío"],
        datasets: [{
            data: [58.6,41.4],
            backgroundColor: ["#9333ea","#fb7185"]
        }]
    },
    options: donutOptions
});

// =========================
// ANIMACIÓN DE SECCIONES
// =========================

const observer = new IntersectionObserver(entries => {
    entries.forEach(entry => {
        if (entry.isIntersecting) {
            entry.target.classList.add("show");
        }
    });
});

document.querySelectorAll(".dashboard-section, .methodology, .conclusions").forEach(section => {
    section.classList.add("hidden");
    observer.observe(section);
});

// =========================
// BOTÓN VOLVER ARRIBA
// =========================

const topBtn = document.getElementById("topBtn");

window.addEventListener("scroll", () => {
    topBtn.style.display = window.scrollY > 500 ? "block" : "none";
});

topBtn.addEventListener("click", () => {
    window.scrollTo({ top: 0, behavior: "smooth" });
});