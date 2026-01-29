// Buenos Amigos - Main JavaScript File

// Empty data for new site start
const sampleCases = [];

// Map variables
let map;
let markers = [];
let currentFilter = 'all';

// Initialize the application
document.addEventListener('DOMContentLoaded', function() {
    initializeMap();
    setupEventListeners();
    populateRecentCases();
    animateStats();
    setupScrollAnimations();
});

// Initialize Leaflet map
function initializeMap() {
    // Center on Buenos Aires province
    map = L.map('map').setView([-34.6118, -58.3960], 10);
    
    // Add tile layer
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© OpenStreetMap contributors'
    }).addTo(map);
    
    // No markers for new site
    addMarkersToMap();
}

// Add markers to the map
function addMarkersToMap() {
    // Empty for new site
    markers = [];
}

// Setup event listeners
function setupEventListeners() {
    // Mobile menu toggle
    const mobileMenuBtn = document.getElementById('mobile-menu-btn');
    const mobileMenu = document.getElementById('mobile-menu');
    
    if (mobileMenuBtn && mobileMenu) {
        mobileMenuBtn.addEventListener('click', function() {
            mobileMenu.classList.toggle('hidden');
        });
    }
    
    // Filter buttons - disabled for new site
    const filterButtons = document.querySelectorAll('.filter-btn');
    filterButtons.forEach(button => {
        button.addEventListener('click', function() {
            // Show message for empty site
            showNotification('Aún no hay casos registrados. Sé el primero en publicar!', 'info');
        });
    });
}

// Populate recent cases sidebar
function populateRecentCases() {
    const recentCasesContainer = document.getElementById('recent-cases');
    if (!recentCasesContainer) return;
    
    recentCasesContainer.innerHTML = `
        <div class="text-center py-8 text-gray-500">
            <div class="text-4xl mb-4">🐾</div>
            <p class="text-sm">Aún no hay casos registrados</p>
            <p class="text-xs mt-2">Sé el primero en publicar!</p>
        </div>
    `;
}

// Focus on case - disabled for new site
function focusOnCase(caseId) {
    showNotification('Aún no hay casos registrados en el mapa', 'info');
}

// Format date for display
function formatDate(dateString) {
    const date = new Date(dateString);
    const now = new Date();
    const diffTime = Math.abs(now - date);
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    
    if (diffDays === 1) return 'Hoy';
    if (diffDays === 2) return 'Ayer';
    if (diffDays <= 7) return `Hace ${diffDays - 1} días`;
    
    return date.toLocaleDateString('es-ES');
}

// Animate statistics numbers
function animateStats() {
    const stats = [
        { id: 'animals-helped', target: 0 },
        { id: 'families-reunited', target: 0 },
        { id: 'adoptions-success', target: 0 },
        { id: 'volunteers-active', target: 0 }
    ];
    
    stats.forEach(stat => {
        const element = document.getElementById(stat.id);
        if (element) {
            element.textContent = stat.target.toString();
        }
    });
}

// Setup scroll animations
function setupScrollAnimations() {
    const revealElements = document.querySelectorAll('.reveal-element');
    
    const revealObserver = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                anime({
                    targets: entry.target,
                    opacity: [0, 1],
                    translateY: [20, 0],
                    duration: 600,
                    easing: 'easeOutQuad'
                });
                revealObserver.unobserve(entry.target);
            }
        });
    }, {
        threshold: 0.1,
        rootMargin: '0px 0px -50px 0px'
    });
    
    revealElements.forEach(element => {
        element.style.opacity = '0';
        revealObserver.observe(element);
    });
}

// Utility functions
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `fixed top-4 right-4 p-4 rounded-lg shadow-lg z-50 ${
        type === 'success' ? 'bg-green-100 text-green-800' :
        type === 'error' ? 'bg-red-100 text-red-800' :
        'bg-blue-100 text-blue-800'
    }`;
    notification.textContent = message;
    
    document.body.appendChild(notification);
    
    // Animate in
    anime({
        targets: notification,
        opacity: [0, 1],
        translateX: [100, 0],
        duration: 300,
        easing: 'easeOutQuad'
    });
    
    // Remove after 3 seconds
    setTimeout(() => {
        anime({
            targets: notification,
            opacity: [1, 0],
            translateX: [0, 100],
            duration: 300,
            easing: 'easeInQuad',
            complete: () => {
                if (document.body.contains(notification)) {
                    document.body.removeChild(notification);
                }
            }
        });
    }, 3000);
}

// Export functions for use in other files
window.BuenosAmigos = {
    showNotification,
    focusOnCase
};