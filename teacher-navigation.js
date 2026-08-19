// Teacher Dashboard Navigation
document.addEventListener('DOMContentLoaded', function() {
    console.log('Teacher navigation initialized');
    
    // Initialize navigation
    const navItems = document.querySelectorAll('.nav-item');
    navItems.forEach(function(navItem) {
        navItem.addEventListener('click', function(e) {
            e.preventDefault();
            
            // Remove active class from all nav items
            navItems.forEach(function(item) {
                item.classList.remove('active');
            });
            
            // Add active class to clicked nav item
            this.classList.add('active');
            
            // Get the view ID from the data attribute
            const viewId = this.getAttribute('data-view-id');
            
            // Hide all content views
            const contentViews = document.querySelectorAll('.content-view');
            contentViews.forEach(function(view) {
                view.classList.remove('active');
            });
            
            // Show the selected content view
            const targetView = document.getElementById(viewId);
            if (targetView) {
                targetView.classList.add('active');
            }
        });
    });
});