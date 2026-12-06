
$(document).ready(function () {
    $('#Top .Toolbar1 .CentreBox .Menu .List1 li').click(function () {
        var index = $(this).parent().children().index(this);
        $(this).parent().children().each(function () {
            if ($(this).hasClass('Select')) {
                $(this).removeClass('Select');
            }
        });
        $(this).addClass('Select');

        $('#Top .Toolbar2 .CentreBox .Menu').each(function () {
            if (!$(this).hasClass('Hide')) {
                $(this).addClass('Hide');
            }
        });
        $('#Top .Toolbar2 .CentreBox .Menu').eq(index).removeClass('Hide');
		var li = $('#Top .Toolbar2 .CentreBox .Menu').eq(index).children("ul").children("li");
		if(li.length == 0)
		{
			$('#Top .Toolbar2').addClass('Hide');
		}
		else {
			$('#Top .Toolbar2').removeClass('Hide');
		}
		
    });

    $('#Top .Toolbar2 .CentreBox .Menu ul li a').click(function () {
        var index = $('#Top .Toolbar2 .CentreBox .Menu ul li a').index(this);
        $('#Top .Toolbar2 .CentreBox .Menu ul li').each(function () {
            if ($(this).hasClass('Select')) {
                $(this).removeClass('Select');
            }
        });
        $(this).parent().addClass('Select');
    });
});